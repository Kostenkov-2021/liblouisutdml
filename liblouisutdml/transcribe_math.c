/* liblouisutdml Braille Transcription Library

   This file may contain code borrowed from the Linux screenreader
   BRLTTY, copyright (C) 1999-2006 by
   the BRLTTY Team

   Copyright (C) 2004, 2005, 2006
   ViewPlus Technologies, Inc. www.viewplus.com
   and
   JJB Software, Inc. www.jjb-software.com
   All rights reserved

   This file is free software; you can redistribute it and/or modify it
   under the terms of the Lesser or Library GNU General Public License 
   as published by the
   Free Software Foundation; either version 3, or (at your option) any
   later version.

   This file is distributed in the hope that it will be useful, but
   WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the 
   Library GNU General Public License for more details.

   You should have received a copy of the Library GNU General Public 
   License along with this program; see the file COPYING.  If not, write to
   the Free Software Foundation, 51 Franklin Street, Fifth Floor,
   Boston, MA 02110-1301, USA.

   Maintained by John J. Boyer john.boyer@abilitiessoft.org
   */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "louisutdml.h"

static int mathTrans ();
static void mathCreateBrlNode ();
static void mathText (xmlNode * node, int action);
static xmlNode *curLink;

int
transcribe_math (xmlNode * node, int action)
{
  StyleType *style;
  xmlNode *child;
  int branchCount = 0;
  logMessage(LOU_LOG_DEBUG, "Begin transcribe_math");
  if (node == NULL)
    return 0;
  if (action == 0)
    {
      logMessage(LOU_LOG_DEBUG, "Math node action==0");
      insert_translation (ud->main_braille_table);
      curLink = node;
      if (ud->format_for == utd)
        {
          mathCreateBrlNode ();
        }
    }
  else
    {
      logMessage(LOU_LOG_DEBUG, "Math node action!=0");
      push_sem_stack (node);
    }
  switch (ud->stack[ud->top])
    {
    case skip:
      logMessage(LOU_LOG_DEBUG, "Math node skip");
      if (action != 0)
        pop_sem_stack ();
      return 1;
    case reverse:
      logMessage(LOU_LOG_DEBUG, "Math node reverse");
      do_reverse (node);
      break;
    default:
      break;
    }
  if ((style = is_style (node)) != NULL)
    {
      logMessage(LOU_LOG_DEBUG, "Math node start style");
      mathTrans ();
      start_style (style, node);
    }
  child = node->children;
  while (child)
    {
      insert_code (node, branchCount);
      branchCount++;
      switch (child->type)
	{
	case XML_ELEMENT_NODE:
	  transcribe_math (child, 1);
	  break;
	case XML_TEXT_NODE:
	  mathText (child, 1);
	  break;
	case XML_CDATA_SECTION_NODE:
	  transcribe_cdataSection (child);
	  break;
	default:
	  break;
	}
      child = child->next;
    }
  insert_code (node, branchCount);
  insert_code (node, -1);
  if (style)
    {
      logMessage(LOU_LOG_DEBUG, "Math node end style");
      mathTrans ();
      end_style ();
    }
  /* The caller owns the entry frame (action == 0). Only recursive calls
   * push a frame here; popping the caller's frame breaks inline math. */
  if (action != 0)
    pop_sem_stack ();
  if (action == 0)
    mathTrans ();
  logMessage(LOU_LOG_DEBUG, "Finish transcribe_math");
  return 1;
}

static int
translateMathChunk ()
{
  int translationLength;
  int translatedLength;
  int k;
  if (ud->text_length == 0)
    return 1;
  translatedLength = MAX_TRANS_LENGTH - ud->translated_length;
  translationLength = ud->text_length;
  if (ud->format_for == utd)
    {
      ud->text_buffer[ud->text_length++] = LOU_ENDSEGMENT;
      translationLength++;
      k = lou_translate (ud->mathexpr_table_name,
			 ud->text_buffer,
			 &translationLength,
			 &ud->
			 translated_buffer[ud->translated_length],
			 &translatedLength,
			 ud->typeform, NULL, NULL,
			 NULL, NULL, dotsIO);
      ud->in_sync = 0;
      memset (ud->typeform, 0, sizeof (ud->typeform));
      ud->text_length = 0;
      if (!k)
	{
	  logMessage (LOU_LOG_ERROR, "Could not open table %s", ud->mathexpr_table_name);
	  ud->mathexpr_table_name = NULL;
	  return 0;
	}
      if ((ud->translated_length + translatedLength) < MAX_TRANS_LENGTH)
	  ud->translated_length += translatedLength;
      else
	ud->translated_length = MAX_TRANS_LENGTH;
    }
  else
    insert_translation (ud->mathexpr_table_name);
  return 1;
}

static void
appendTranslatedMathMarker (widechar marker)
{
  if (ud->translated_length + 2 >= MAX_TRANS_LENGTH)
    return;
  if (ud->format_for == utd)
    {
      ud->translated_buffer[ud->translated_length++] =
        LOU_DOTS | LOU_DOT_11 | LOU_DOT_1;
      ud->translated_buffer[ud->translated_length++] = marker == 'c' ?
        LOU_DOTS | LOU_DOT_1 | LOU_DOT_4 :
        LOU_DOTS | LOU_DOT_1 | LOU_DOT_2 | LOU_DOT_3 | LOU_DOT_5;
    }
  else
    {
      ud->translated_buffer[ud->translated_length++] = 0x1b;
      ud->translated_buffer[ud->translated_length++] = marker;
    }
}

/* Column-layout markers are formatter instructions, not mathematical text.
 * Keep them outside Liblouis translation so alphabet signs and display-table
 * encodings cannot change the ESC+c / ESC+r contract. */
static int
mathTrans ()
{
  widechar *source;
  int sourceLength;
  int start;
  int k;

  if (ud->text_length == 0)
    return 1;
  ud->needs_editing = 1;
  /* Preserve the original translation path unless explicitly requested by
   * the configuration. Ordinary expressions need no temporary allocation. */
  if (!ud->math_table_layout)
    return translateMathChunk ();
  sourceLength = ud->text_length;
  for (k = 0; k + 1 < sourceLength; k++)
    if (ud->text_buffer[k] == 0x1b &&
        (ud->text_buffer[k + 1] == 'c' || ud->text_buffer[k + 1] == 'r'))
      break;
  if (k + 1 >= sourceLength)
    return translateMathChunk ();
  source = malloc (sourceLength * sizeof (widechar));
  if (source == NULL)
    return translateMathChunk ();
  memcpy (source, ud->text_buffer, sourceLength * sizeof (widechar));

  start = 0;
  for (k = 0; k + 1 < sourceLength; k++)
    if (source[k] == 0x1b && (source[k + 1] == 'c' || source[k + 1] == 'r'))
      {
        int before = ud->translated_length;
        ud->text_length = k - start;
        if (ud->text_length > 0)
          memcpy (ud->text_buffer, &source[start],
                  ud->text_length * sizeof (widechar));
        translateMathChunk ();
        if (start > 0 && ud->translated_length > before &&
            ud->translated_buffer[before] == ' ')
          {
            memmove (&ud->translated_buffer[before],
                     &ud->translated_buffer[before + 1],
                     (ud->translated_length - before - 1) * sizeof (widechar));
            ud->translated_length--;
          }
        appendTranslatedMathMarker (source[k + 1]);
        start = k + 2;
        k++;
      }
  ud->text_length = sourceLength - start;
  if (ud->text_length > 0)
    memcpy (ud->text_buffer, &source[start],
            ud->text_length * sizeof (widechar));
  {
    int before = ud->translated_length;
    translateMathChunk ();
    if (start > 0 && ud->translated_length > before &&
        ud->translated_buffer[before] == ' ')
      {
        memmove (&ud->translated_buffer[before],
                 &ud->translated_buffer[before + 1],
                 (ud->translated_length - before - 1) * sizeof (widechar));
        ud->translated_length--;
      }
  }
  free (source);
  return 1;
}

static void
mathText (xmlNode * node, int action)
{
    insert_utf8 (node->content);
}

static void
mathCreateBrlNode ()
{
  xmlNode *curBrlNode;
  xmlNode *newNode = xmlNewNode (NULL, (xmlChar *) "brl");
  xmlSetProp (newNode, (xmlChar *) "modifiers", (xmlChar *) "notext");
  curBrlNode = xmlAddNextSibling (curLink, newNode);
  link_brl_node (curBrlNode);
  curLink = curBrlNode;
}
