/* Optional, configuration-selected XML preprocessing. LGPL-3.0-or-later. */
#include "config.h"
#include "louisutdml.h"
#ifdef HAVE_LIBXSLT
#include <libxslt/transform.h>
#include <libxslt/xsltutils.h>
#include <libxslt/security.h>

/* A stylesheet is a self-contained configuration file, not a document-supplied
 * resource. Imports/includes are deliberately unsupported so compilation cannot
 * load resources before the per-transformation security policy is installed. */
static int
has_external_stylesheet (xmlNode *node)
{
  for (; node != NULL; node = node->next)
    {
      if (node->type == XML_ELEMENT_NODE && node->ns != NULL &&
          xmlStrEqual (node->ns->href,
                       BAD_CAST "http://www.w3.org/1999/XSL/Transform") &&
          (xmlStrEqual (node->name, BAD_CAST "include") ||
           xmlStrEqual (node->name, BAD_CAST "import")))
        return 1;
      if (has_external_stylesheet (node->children))
        return 1;
    }
  return 0;
}

static int
is_xml_document (xmlDoc *doc)
{
  xmlNode *node;
  int roots = 0;
  if (doc == NULL)
    return 0;
  for (node = doc->children; node != NULL; node = node->next)
    {
      if (node->type == XML_ELEMENT_NODE)
        roots++;
      else if (node->type != XML_COMMENT_NODE && node->type != XML_PI_NODE &&
               !xmlIsBlankNode (node))
        return 0;
    }
  return roots == 1;
}
#endif

int
transform_input_document (void)
{
  if (ud->input_transform == NULL || ud->input_transform[0] == 0)
    return 1;
#ifdef HAVE_LIBXSLT
  {
    char path[MAXNAMELEN];
    xmlDoc *stylesheet_doc = NULL;
    xmlDoc *result = NULL;
    xsltStylesheet *stylesheet = NULL;
    xsltTransformContext *context = NULL;
    xsltSecurityPrefs *security = NULL;
    int ok = 0;
    if (!find_file (ud->input_transform, path))
      goto cleanup;
    stylesheet_doc = xmlReadFile (path, NULL, XML_PARSE_NONET);
    if (stylesheet_doc == NULL || stylesheet_doc->intSubset != NULL ||
        stylesheet_doc->extSubset != NULL ||
        has_external_stylesheet (xmlDocGetRootElement (stylesheet_doc)))
      goto cleanup;
    stylesheet = xsltParseStylesheetDoc (stylesheet_doc);
    if (stylesheet == NULL)
      goto cleanup;
    stylesheet_doc = NULL; /* The stylesheet owns this document. */
    context = xsltNewTransformContext (stylesheet, ud->doc);
    security = xsltNewSecurityPrefs ();
    if (context == NULL || security == NULL)
      goto cleanup;
    if (xsltSetSecurityPrefs (security, XSLT_SECPREF_READ_FILE, xsltSecurityForbid) ||
        xsltSetSecurityPrefs (security, XSLT_SECPREF_READ_NETWORK, xsltSecurityForbid) ||
        xsltSetSecurityPrefs (security, XSLT_SECPREF_WRITE_FILE, xsltSecurityForbid) ||
        xsltSetSecurityPrefs (security, XSLT_SECPREF_WRITE_NETWORK, xsltSecurityForbid) ||
        xsltSetSecurityPrefs (security, XSLT_SECPREF_CREATE_DIRECTORY, xsltSecurityForbid) ||
        xsltSetCtxtSecurityPrefs (security, context))
      goto cleanup;
    result = xsltApplyStylesheetUser (stylesheet, ud->doc, NULL, NULL, NULL, context);
    if (context->state != XSLT_STATE_OK || !is_xml_document (result))
      goto cleanup;
    if (result->encoding == NULL)
      result->encoding = xmlStrdup (BAD_CAST "UTF-8");
    ok = 1;
  cleanup:
    if (context != NULL) xsltFreeTransformContext (context);
    if (security != NULL) xsltFreeSecurityPrefs (security);
    if (stylesheet != NULL) xsltFreeStylesheet (stylesheet);
    if (stylesheet_doc != NULL) xmlFreeDoc (stylesheet_doc);
    /* The transform context can still refer to the input document during
     * cleanup. Replace the input only after all such references are gone. */
    if (ok)
      {
        xmlFreeDoc (ud->doc);
        ud->doc = result;
        result = NULL;
      }
    if (result != NULL) xmlFreeDoc (result);
    if (!ok)
      logMessage (LOU_LOG_ERROR, "Input transformation failed: %s", ud->input_transform);
    return ok;
  }
#else
  logMessage (LOU_LOG_ERROR, "inputTransform requires a build with libxslt");
  return 0;
#endif
}
