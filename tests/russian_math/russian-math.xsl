<?xml version="1.0" encoding="UTF-8"?>
<!-- Russian MathML to the liblouis structural input contract.
     Copyright (C) 2026 Danil Kostenkov. LGPL-3.0-or-later. -->
<xsl:stylesheet xmlns:m="http://www.w3.org/1998/Math/MathML" xmlns:xsl="http://www.w3.org/1999/XSL/Transform" version="1.0" exclude-result-prefixes="m">
 <!-- Accept MathML namespace elements and legacy unqualified MathML, as
      the generic semantic matcher does. Do not select unrelated namespaces. -->
 <xsl:output method="xml" encoding="UTF-8" />
 <xsl:strip-space elements="*" />
 <xsl:variable name="digits" select="'0123456789'" />
 <xsl:variable name="lowered" select="'₀₁₂₃₄₅₆₇₈₉'" />
 <xsl:variable name="periodic" select="'&#xf560;&#xf561;&#xf562;&#xf563;&#xf564;&#xf565;&#xf566;&#xf567;&#xf568;&#xf569;'" />
 <xsl:variable name="latin" select="'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'" />
 <xsl:variable name="vowels" select="'аеёиоуыэюяАЕЁИОУЫЭЮЯ'" />
 <xsl:template match="@*|node()">
  <xsl:copy>
   <xsl:apply-templates select="@*|node()" />
  </xsl:copy>
 </xsl:template>
 <xsl:template name="unnumbered">
  <xsl:param name="text" select="string(.)" />
  <!-- Split in halves: depth stays logarithmic for long numeric tokens. -->
  <xsl:choose>
   <xsl:when test="string-length($text)>1">
    <xsl:variable name="half" select="floor(string-length($text) div 2)" />
    <xsl:call-template name="unnumbered">
     <xsl:with-param name="text" select="substring($text,1,$half)" />
    </xsl:call-template>
    <xsl:call-template name="unnumbered">
     <xsl:with-param name="text" select="substring($text,$half+1)" />
    </xsl:call-template>
   </xsl:when>
   <xsl:when test="string-length($text)=1 and contains($digits,$text)">&#xf401;<xsl:value-of select="$text" /></xsl:when>
  </xsl:choose>
 </xsl:template>
 <xsl:template name="latin-token">
  <xsl:param name="node" select="." />
  <xsl:choose>
   <xsl:when test="string-length($node) and not(translate($node,$latin,''))">
    <rtoken>
     <xsl:choose>
      <xsl:when test="contains('ABCDEFGHIJKLMNOPQRSTUVWXYZ',substring($node,1,1))">&#xf5d1;</xsl:when>
      <xsl:otherwise>&#xf5d0;</xsl:otherwise>
     </xsl:choose>
     <xsl:value-of select="translate($node,$latin,'&#xf600;&#xf601;&#xf602;&#xf603;&#xf604;&#xf605;&#xf606;&#xf607;&#xf608;&#xf609;&#xf60a;&#xf60b;&#xf60c;&#xf60d;&#xf60e;&#xf60f;&#xf610;&#xf611;&#xf612;&#xf613;&#xf614;&#xf615;&#xf616;&#xf617;&#xf618;&#xf619;&#xf600;&#xf601;&#xf602;&#xf603;&#xf604;&#xf605;&#xf606;&#xf607;&#xf608;&#xf609;&#xf60a;&#xf60b;&#xf60c;&#xf60d;&#xf60e;&#xf60f;&#xf610;&#xf611;&#xf612;&#xf613;&#xf614;&#xf615;&#xf616;&#xf617;&#xf618;&#xf619;')" />
    </rtoken>
   </xsl:when>
   <xsl:otherwise>
    <xsl:apply-templates select="$node" />
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 <xsl:template name="russianFunctionArgument">
  <xsl:call-template name="latin-token" />
 </xsl:template>
 <xsl:template name="russianContinuedNumber">
  <xsl:call-template name="unnumbered" />
 </xsl:template>
 <xsl:template name="function-token">
  <xsl:param name="name" select="string(.)" />
  <xsl:choose>
   <xsl:when test="$name='sin'">&#xf510;</xsl:when>
   <xsl:when test="$name='cos'">&#xf511;</xsl:when>
   <xsl:when test="$name='tg'">&#xf512;</xsl:when>
   <xsl:when test="$name='ctg'">&#xf513;</xsl:when>
   <xsl:when test="$name='arcsin'">&#xf514;</xsl:when>
   <xsl:when test="$name='arccos'">&#xf515;</xsl:when>
   <xsl:when test="$name='arctg'">&#xf516;</xsl:when>
   <xsl:when test="$name='arcctg'">&#xf517;</xsl:when>
   <xsl:when test="$name='log'">&#xf518;</xsl:when>
   <xsl:when test="$name='lg'">&#xf519;</xsl:when>
   <xsl:when test="$name='ln'">&#xf51a;</xsl:when>
   <xsl:when test="$name='max'">&#xf51b;</xsl:when>
   <xsl:when test="$name='min'">&#xf51c;</xsl:when>
   <xsl:when test="$name='exp'">&#xf51d;</xsl:when>
   <xsl:when test="$name='lim'">&#xf51e;</xsl:when>
  </xsl:choose>
 </xsl:template>
 <xsl:template name="russianFunction">
  <xsl:call-template name="function-token" />
  <xsl:if test="following-sibling::*[1][self::*[self::m:mi or self::mi]]">&#xf51f;</xsl:if>
 </xsl:template>
 <xsl:template name="russianFunctionStructure">
  <xsl:call-template name="function-token">
   <xsl:with-param name="name" select="string(*[1])" />
  </xsl:call-template>
  <xsl:variable name="indicator">
   <xsl:choose>
    <xsl:when test="self::*[self::m:msub or self::msub]">&#xf320;</xsl:when>
    <xsl:otherwise>&#xf321;</xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:value-of select="$indicator" />
  <xsl:choose>
   <xsl:when test="*[2][self::*[self::m:mn or self::mn]][string-length(.) and not(translate(.,$digits,''))]">
    <xsl:value-of select="translate(*[2],$digits,$lowered)" />
   </xsl:when>
   <xsl:otherwise>
    <xsl:apply-templates select="*[2]" />&#xf402;<xsl:value-of select="$indicator" />
   </xsl:otherwise>
  </xsl:choose>
  <xsl:if test="following-sibling::*[1][self::*[self::m:mi or self::mi]][contains($latin,substring(.,1,1))]">&#xf51f;</xsl:if>
 </xsl:template>
 <xsl:template name="russianIntegerStructure">
  <xsl:choose>
   <xsl:when test="self::*[self::m:mroot or self::mroot]">&#xf32a;<xsl:value-of select="translate(*[2],$digits,$lowered)" />&#xf402;&#xf321;<xsl:apply-templates select="*[1]" />&#xf32b;</xsl:when>
   <xsl:otherwise>
    <xsl:apply-templates select="*[1]" />
    <xsl:choose>
     <xsl:when test="self::*[self::m:msub or self::msub]">&#xf320;</xsl:when>
     <xsl:when test="self::*[self::m:msup or self::msup]">&#xf321;</xsl:when>
    </xsl:choose>
    <xsl:choose>
     <xsl:when test="*[2][self::*[self::m:mn or self::mn]]">
      <xsl:value-of select="translate(*[2],$digits,$lowered)" />
     </xsl:when>
     <xsl:otherwise>
      <xsl:apply-templates select="*[2]" />
     </xsl:otherwise>
    </xsl:choose>
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 <xsl:template name="russianFraction">
  <xsl:variable name="n" select="*[1]" />
  <xsl:variable name="d" select="*[2]" />
  <xsl:variable name="simpleN" select="$n[self::*[self::m:mi or self::mi] or (self::*[self::m:mn or self::mn] and string-length(.) and not(translate(.,'0123456789,','')))]" />
  <xsl:variable name="simpleD" select="$d[self::*[self::m:mi or self::mi] or (self::*[self::m:mn or self::mn] and string-length(.) and not(translate(.,'0123456789,','')))]" />
  <xsl:variable name="signed" select="$d[self::*[self::m:mrow or self::mrow]][count(*)=2][*[1][self::*[self::m:mo or self::mo]][.='+' or .='-' or .='−']][*[2][self::*[self::m:mi or self::mi] or (self::*[self::m:mn or self::mn] and string-length(.) and not(translate(.,'0123456789,','')))]]" />
  <xsl:choose>
   <xsl:when test="not(ancestor::*[self::m:mfrac or self::mfrac]) and $simpleN and ($simpleD or $signed)">
    <xsl:apply-templates select="$n" />
    <xsl:if test="not($n[self::*[self::m:mn or self::mn]][not(translate(.,$digits,''))] and $d[self::*[self::m:mn or self::mn]][not(translate(.,$digits,''))])">&#xf503;</xsl:if>
    <xsl:if test="$signed">
     <xsl:choose>
      <xsl:when test="$d/*[1]='+'">&#xf5c2;</xsl:when>
      <xsl:otherwise>&#xf5c1;</xsl:otherwise>
     </xsl:choose>
    </xsl:if>
    <xsl:for-each select="$d[not($signed)] | $signed/*[2]">
     <xsl:choose>
      <xsl:when test="self::*[self::m:mn or self::mn] and not(translate(.,$digits,''))">
       <xsl:value-of select="translate(.,$digits,$lowered)" />
      </xsl:when>
      <xsl:otherwise>
       <xsl:apply-templates select="." />
      </xsl:otherwise>
     </xsl:choose>
    </xsl:for-each>
   </xsl:when>
   <xsl:when test="$n and $d">
    <xsl:if test="not(ancestor::*[self::m:mfrac or self::mfrac]) and parent::*[self::m:mrow or self::mrow] and (preceding-sibling::*[1][self::*[self::m:mn or self::mn]][string-length(.) and not(translate(.,$digits,''))] or preceding-sibling::*[1][self::*[self::m:mo or self::mo]]/preceding-sibling::*[1][self::*[self::m:mn or self::mn]][string-length(.) and not(translate(.,$digits,''))])">&#xf534;</xsl:if>&#xf500;<xsl:apply-templates select="$n" />
    <xsl:text> </xsl:text>&#xf503;<xsl:apply-templates select="$d" />&#xf501;</xsl:when>
  </xsl:choose>
 </xsl:template>
 <xsl:template name="russianMixedNumber">
  <xsl:variable name="f" select="*[self::m:mfrac or self::mfrac][1]" />
  <xsl:apply-templates select="*[1]" />
  <xsl:choose>
   <xsl:when test="$f/*[1][self::*[self::m:mn or self::mn]][string-length(.) and not(translate(.,$digits,''))] and $f/*[2][self::*[self::m:mn or self::mn]][string-length(.) and not(translate(.,$digits,''))]">&#xf504;<xsl:for-each select="$f/*[1]">
     <xsl:call-template name="unnumbered" />
    </xsl:for-each>
    <xsl:value-of select="translate($f/*[2],$digits,$lowered)" />
   </xsl:when>
   <xsl:otherwise>
    <xsl:for-each select="$f">
     <xsl:call-template name="russianFraction" />
    </xsl:for-each>
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 <xsl:template name="russianPeriodicDecimal">
  <xsl:variable name="prefix">
   <xsl:choose>
    <xsl:when test="self::*[self::m:mn or self::mn]">
     <xsl:value-of select="substring-before(.,'(')" />
    </xsl:when>
    <xsl:otherwise>
     <xsl:value-of select="*[1]" />
    </xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:value-of select="substring-before($prefix,',')" />&#xf55a;<xsl:value-of select="translate(substring-after($prefix,','),$digits,$periodic)" />&#xf55b;<xsl:choose>
   <xsl:when test="self::*[self::m:mn or self::mn]">
    <xsl:value-of select="translate(substring-before(substring-after(.,'('),')'),$digits,$periodic)" />
   </xsl:when>
   <xsl:otherwise>
    <xsl:value-of select="translate(*[3],$digits,$periodic)" />
   </xsl:otherwise>
  </xsl:choose>&#xf55c;</xsl:template>
 <xsl:template name="russianGeometryPrefix">
  <xsl:value-of select="translate(.,'∠△⌒','&#xf558;&#xf559;&#xf557;')" />&#xf51f;</xsl:template>
 <xsl:template name="russianGeometryRelation">
  <xsl:if test=".='∼' or .='~'">
   <xsl:text> </xsl:text>
  </xsl:if>
  <xsl:value-of select="translate(.,'∥⊥⟂∼~','&#xf5ad;&#xf5ae;&#xf5ae;&#xf5af;&#xf5af;')" />
 </xsl:template>
 <xsl:template name="russianSetOperator">
  <xsl:if test="contains('∈⊂∩∪∖⇒⇐⇔',.)">
   <xsl:text> </xsl:text>
  </xsl:if>
  <xsl:value-of select="translate(.,'∈∉⊂⊄∩∪∖∅⇒⇐⇔∀∃⁢','&#xf5a0;&#xf5a1;&#xf5a2;&#xf5a3;&#xf5a4;&#xf5a5;&#xf5a6;&#xf5a7;&#xf5a8;&#xf5a9;&#xf5aa;&#xf5ab;&#xf5ac;&#xf5c0;')" />
  <xsl:if test=".='∈' or .='⊂'">
   <xsl:text> </xsl:text>
  </xsl:if>
 </xsl:template>
 <xsl:template name="russianMark">
  <xsl:variable name="base" select="*[1]" />
  <xsl:variable name="mark" select="string(*[2])" />
  <xsl:choose>
   <xsl:when test="self::*[self::m:mover or self::mover] and ($mark='→' or $mark='⟶' or $mark='¯' or $mark='‾' or $mark='_')">
    <xsl:call-template name="latin-token">
     <xsl:with-param name="node" select="$base" />
    </xsl:call-template>
    <xsl:choose>
     <xsl:when test="$mark='→' or $mark='⟶'">
      <xsl:choose>
       <xsl:when test="string-length($base)&gt;1">&#xf551;</xsl:when>
       <xsl:otherwise>&#xf550;</xsl:otherwise>
      </xsl:choose>
     </xsl:when>
     <xsl:otherwise>
      <xsl:choose>
       <xsl:when test="string-length($base)&gt;1">&#xf553;</xsl:when>
       <xsl:otherwise>&#xf552;</xsl:otherwise>
      </xsl:choose>
     </xsl:otherwise>
    </xsl:choose>
   </xsl:when>
   <xsl:when test="self::*[self::m:mover or self::mover] and ($mark='⌒' or $mark='⏜')">&#xf557;<xsl:call-template name="latin-token">
     <xsl:with-param name="node" select="$base" />
    </xsl:call-template>
   </xsl:when>
   <xsl:otherwise>
    <xsl:variable name="chars" select="&quot;‾¯_―'′*∗×○□~^ˇ→⟶←⟵+−-&quot;" />
    <xsl:variable name="tokens" select="'&#xf540;&#xf540;&#xf540;&#xf540;&#xf541;&#xf541;&#xf542;&#xf542;&#xf543;&#xf544;&#xf545;&#xf546;&#xf547;&#xf548;&#xf54b;&#xf54b;&#xf54c;&#xf54c;&#xf54d;&#xf54e;&#xf54e;'" />
    <xsl:variable name="first" select="substring($mark,1,1)" />
    <xsl:variable name="valid" select="string-length($mark)=1 or (string-length($mark)&lt;=3 and not(translate($mark,$first,'')) and contains(&quot;_*+^-~'&quot;,$first))" />
    <xsl:if test="$valid and contains($chars,$first) and string-length($first)">
     <xsl:variable name="token" select="translate($first,$chars,$tokens)" />
     <xsl:variable name="compound" select="$base[self::*[self::m:mrow or self::mrow] or self::*[self::m:mfrac or self::mfrac] or self::*[self::m:msqrt or self::msqrt] or self::*[self::m:mroot or self::mroot] or self::*[self::m:mtable or self::mtable]]" />
     <xsl:if test="$compound">&#xf570;</xsl:if>
     <xsl:apply-templates select="$base" />
     <xsl:if test="$compound">&#xf571;</xsl:if>
     <xsl:choose>
      <xsl:when test="self::*[self::m:munder or self::munder]">&#xf533;</xsl:when>
      <xsl:when test="self::*[self::m:mover or self::mover] and not(contains('&#xf540;&#xf546;&#xf547;&#xf548;&#xf54b;&#xf54c;',$token))">&#xf532;</xsl:when>
      <xsl:when test="self::*[self::m:msup or self::msup] and not(contains('&#xf541;&#xf542;&#xf543;&#xf54d;&#xf54e;',$token))">&#xf530;</xsl:when>
      <xsl:when test="not(self::*[self::m:mover or self::mover] or self::*[self::m:munder or self::munder] or self::*[self::m:msup or self::msup])">&#xf531;</xsl:when>
     </xsl:choose>
     <xsl:value-of select="translate($mark,$chars,$tokens)" />
    </xsl:if>
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 <xsl:template name="script-group">
  <xsl:param name="nodes" />
  <xsl:param name="indicator" />
  <xsl:variable name="scripts" select="$nodes[not(self::*[self::m:none or self::none] or self::*[self::m:mprescripts or self::mprescripts])]" />
  <xsl:if test="$scripts">
   <xsl:value-of select="$indicator" />
   <xsl:choose>
    <xsl:when test="not($scripts[not(self::*[self::m:mn or self::mn]) or not(string-length(.)) or translate(.,$digits,'')])">
     <xsl:for-each select="$scripts">
      <xsl:value-of select="translate(.,$digits,$lowered)" />
     </xsl:for-each>
    </xsl:when>
    <xsl:otherwise>
     <xsl:apply-templates select="$scripts" />&#xf402;<xsl:value-of select="$indicator" />
    </xsl:otherwise>
   </xsl:choose>
  </xsl:if>
 </xsl:template>
 <xsl:template name="russianMultiscripts">
  <xsl:variable name="pre" select="*[self::m:mprescripts or self::mprescripts]/following-sibling::*" />
  <xsl:variable name="post" select="*[position()&gt;1][not(self::*[self::m:mprescripts or self::mprescripts] or preceding-sibling::*[self::m:mprescripts or self::mprescripts])]" />
  <xsl:call-template name="script-group">
   <xsl:with-param name="nodes" select="$pre[position() mod 2=1]" />
   <xsl:with-param name="indicator" select="'&#xf320;'" />
  </xsl:call-template>
  <xsl:call-template name="script-group">
   <xsl:with-param name="nodes" select="$pre[position() mod 2=0]" />
   <xsl:with-param name="indicator" select="'&#xf321;'" />
  </xsl:call-template>
  <xsl:apply-templates select="*[1]" />
  <xsl:call-template name="script-group">
   <xsl:with-param name="nodes" select="$post[position() mod 2=1]" />
   <xsl:with-param name="indicator" select="'&#xf320;'" />
  </xsl:call-template>
  <xsl:call-template name="script-group">
   <xsl:with-param name="nodes" select="$post[position() mod 2=0]" />
   <xsl:with-param name="indicator" select="'&#xf321;'" />
  </xsl:call-template>
 </xsl:template>
 <xsl:template name="stack-content">
  <xsl:choose>
   <xsl:when test="self::*[self::m:msrow or self::msrow] or self::*[self::m:mtr or self::mtr] or self::*[self::m:mtd or self::mtd]">
    <xsl:apply-templates select="*" />
   </xsl:when>
   <xsl:when test="self::*[self::m:msline or self::msline]">
    <rtoken>=</rtoken>
   </xsl:when>
   <xsl:otherwise>
    <xsl:apply-templates select="." />
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 <xsl:template name="stack-rows">
  <xsl:param name="rows" />
  <xsl:for-each select="$rows">
   <xsl:choose>
    <xsl:when test="self::*[self::m:msgroup or self::msgroup] or self::*[self::m:mstack or self::mstack]">
     <xsl:for-each select="*">
      <mtr>
       <mtd>
        <xsl:call-template name="stack-content" />
       </mtd>
      </mtr>
     </xsl:for-each>
    </xsl:when>
    <xsl:otherwise>
     <mtr>
      <mtd>
       <xsl:call-template name="stack-content" />
      </mtd>
     </mtr>
    </xsl:otherwise>
   </xsl:choose>
  </xsl:for-each>
 </xsl:template>
 <xsl:template name="russianMathStack">
  <mtable>
   <xsl:call-template name="stack-rows">
    <xsl:with-param name="rows" select="*" />
   </xsl:call-template>
  </mtable>
 </xsl:template>
 <xsl:template name="russianLongDivision">
  <mtable>
   <mtr>
    <mtd>
     <xsl:for-each select="*[3][not(self::*[self::m:mstack or self::mstack])] | *[3][self::*[self::m:mstack or self::mstack]]/*[1]">
      <xsl:call-template name="stack-content" />
     </xsl:for-each>
     <rtoken>
      <xsl:text> ∕ </xsl:text>
     </rtoken>
     <xsl:apply-templates select="*[1]" />
     <rtoken>
      <xsl:text> = </xsl:text>
     </rtoken>
     <xsl:apply-templates select="*[2]" />
    </mtd>
   </mtr>
   <xsl:call-template name="stack-rows">
    <xsl:with-param name="rows" select="*[3][self::*[self::m:mstack or self::mstack]]/*[position()&gt;1] | *[position()&gt;3][not(../*[3][self::*[self::m:mstack or self::mstack]])]" />
   </xsl:call-template>
  </mtable>
 </xsl:template>
 <xsl:template name="recognized">
  <xsl:param name="square" />
  <xsl:param name="container" select="." />
  <xsl:param name="first" select="*[1]" />
  <xsl:param name="last" select="*[last()]" />
  <xsl:variable name="prev" select="$container/preceding-sibling::*[1]" />
  <xsl:variable name="next" select="$container/following-sibling::*[1]" />
  <xsl:variable name="pd" select="$prev[self::*[self::m:mn or self::mn]][string-length(.) and not(translate(.,$digits,''))] or $prev[self::*[self::m:mo or self::mo]][string-length(.)=1 and contains('.,;:!?()[]{}',.)]" />
  <xsl:variable name="nd" select="$next[self::*[self::m:mn or self::mn]][string-length(.) and not(translate(.,$digits,''))] or $next[self::*[self::m:mo or self::mo]][string-length(.)=1 and contains('.,;:!?()[]{}',.)]" />
  <xsl:variable name="fd" select="$first[self::*[self::m:mn or self::mn]][string-length(.) and not(translate(.,$digits,''))] or $first[self::*[self::m:mo or self::mo]][string-length(.)=1 and contains('.,;:!?()[]{}',.)]" />
  <xsl:variable name="ld" select="$last[self::*[self::m:mn or self::mn]][string-length(.) and not(translate(.,$digits,''))] or $last[self::*[self::m:mo or self::mo]][string-length(.)=1 and contains('.,;:!?()[]{}',.)]" />
  <xsl:variable name="pv" select="string-length($prev) and contains($vowels,substring($prev,string-length($prev),1))" />
  <xsl:variable name="lv" select="string-length($last) and contains($vowels,substring($last,string-length($last),1))" />
  <xsl:if test="($square and (($prev and not($prev[self::*[self::m:mspace or self::mspace]]) and not($pv or $pd or $fd)) or ($last and not($lv or $ld or $nd)))) or (not($square) and (not($pd or $fd) or not($ld or $nd)))">yes</xsl:if>
 </xsl:template>
 <xsl:template name="russianRecognizedBracket">
  <xsl:variable name="square" select="../*[1]='[' and ../*[last()]=']'" />
  <xsl:variable name="angle" select="(../*[1]='&lt;' or ../*[1]='⟨') and (../*[last()]='&gt;' or ../*[last()]='⟩')" />
  <xsl:variable name="recognized">
   <xsl:call-template name="recognized">
    <xsl:with-param name="square" select="$square" />
    <xsl:with-param name="container" select=".." />
    <xsl:with-param name="first" select="../*[2]" />
    <xsl:with-param name="last" select="../*[last()-1]" />
   </xsl:call-template>
  </xsl:variable>
  <xsl:choose>
   <xsl:when test="($square or $angle) and string($recognized)='yes'">
    <xsl:value-of select="translate(.,'[]&lt;⟨&gt;⟩','&#xf508;&#xf509;&#xf50a;&#xf50a;&#xf50b;&#xf50b;')" />
   </xsl:when>
   <xsl:otherwise>
    <xsl:value-of select="translate(.,'&lt;&gt;','⟨⟩')" />
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 <xsl:template name="russianFenced">
  <xsl:variable name="open">
   <xsl:choose>
    <xsl:when test="@open">
     <xsl:value-of select="@open" />
    </xsl:when>
    <xsl:otherwise>(</xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:variable name="close">
   <xsl:choose>
    <xsl:when test="@close">
     <xsl:value-of select="@close" />
    </xsl:when>
    <xsl:otherwise>)</xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:variable name="square" select="$open='[' and $close=']'" />
  <xsl:variable name="angle" select="($open='&lt;' or $open='⟨') and ($close='&gt;' or $close='⟩')" />
  <xsl:variable name="recognized">
   <xsl:call-template name="recognized">
    <xsl:with-param name="square" select="$square" />
   </xsl:call-template>
  </xsl:variable>
  <xsl:variable name="separator">
   <xsl:choose>
    <xsl:when test="string-length(@separators)">
     <xsl:value-of select="substring(@separators,1,1)" />
    </xsl:when>
    <xsl:otherwise>,</xsl:otherwise>
   </xsl:choose>
  </xsl:variable>
  <xsl:choose>
   <xsl:when test="($square or $angle) and string($recognized)='yes'">
    <xsl:value-of select="translate($open,'[&lt;⟨','&#xf508;&#xf50a;&#xf50a;')" />
   </xsl:when>
   <xsl:otherwise>
    <xsl:value-of select="translate($open,'&lt;','⟨')" />
   </xsl:otherwise>
  </xsl:choose>
  <xsl:for-each select="*">
   <xsl:if test="position()&gt;1">
    <rtoken>
     <xsl:value-of select="$separator" />
    </rtoken>
   </xsl:if>
   <xsl:apply-templates select="." />
  </xsl:for-each>
  <xsl:choose>
   <xsl:when test="($square or $angle) and string($recognized)='yes'">
    <xsl:value-of select="translate($close,']&gt;⟩','&#xf509;&#xf50b;&#xf50b;')" />
   </xsl:when>
   <xsl:otherwise>
    <xsl:value-of select="translate($close,'&gt;','⟩')" />
   </xsl:otherwise>
  </xsl:choose>
 </xsl:template>
 <xsl:template match="*[self::m:mn or self::mn][contains(.,'(') and contains(.,')') and contains(.,',')]" priority="1983">
  <rtoken>
   <xsl:call-template name="russianPeriodicDecimal" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mrow or self::mrow][count(*)=4][*[self::m:mn or self::mn][1][contains(.,',')]][*[self::m:mo or self::mo][1][normalize-space(.)='(']][*[self::m:mn or self::mn][2][string-length(.)&gt;0 and translate(.,'0123456789','')='']][*[self::m:mo or self::mo][2][normalize-space(.)=')']]" priority="1982">
  <rtoken>
   <xsl:call-template name="russianPeriodicDecimal" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mrow or self::mrow][count(*)=2][*[self::m:mn or self::mn][1][string-length(.)&gt;0 and translate(.,'0123456789','')='']][*[self::m:mfrac or self::mfrac][1]]" priority="1978">
  <rtoken>
   <xsl:call-template name="russianMixedNumber" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mrow or self::mrow][count(*)=3][*[self::m:mn or self::mn][1][string-length(.)&gt;0 and translate(.,'0123456789','')='']][*[self::m:mo or self::mo][1][normalize-space(.)='⁢' or normalize-space(.)='⁤']][*[self::m:mfrac or self::mfrac][1]]" priority="1977">
  <rtoken>
   <xsl:call-template name="russianMixedNumber" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mi or self::mi][contains('|sin|cos|tg|ctg|arcsin|arccos|arctg|arcctg|log|lg|ln|max|min|exp|lim|',concat('|',normalize-space(.),'|'))]" priority="1974">
  <rtoken>
   <xsl:call-template name="russianFunction" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mtext or self::mtext][contains('|sin|cos|tg|ctg|arcsin|arccos|arctg|arcctg|log|lg|ln|max|min|exp|lim|',concat('|',normalize-space(.),'|'))]" priority="1973">
  <rtoken>
   <xsl:call-template name="russianFunction" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mo or self::mo][contains('|sin|cos|tg|ctg|arcsin|arccos|arctg|arcctg|log|lg|ln|max|min|exp|lim|',concat('|',normalize-space(.),'|'))]" priority="1972">
  <rtoken>
   <xsl:call-template name="russianFunction" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:msub or self::msub][count(*)=2][*[1][self::*[self::m:mi or self::mi] or self::*[self::m:mtext or self::mtext] or self::*[self::m:mo or self::mo]][contains('|sin|cos|tg|ctg|arcsin|arccos|arctg|arcctg|log|lg|ln|max|min|exp|lim|',concat('|',normalize-space(.),'|'))]]" priority="1971">
  <rtoken>
   <xsl:call-template name="russianFunctionStructure" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:msup or self::msup][count(*)=2][*[1][self::*[self::m:mi or self::mi] or self::*[self::m:mtext or self::mtext] or self::*[self::m:mo or self::mo]][contains('|sin|cos|tg|ctg|arcsin|arccos|arctg|arcctg|log|lg|ln|max|min|exp|lim|',concat('|',normalize-space(.),'|'))]]" priority="1970">
  <rtoken>
   <xsl:call-template name="russianFunctionStructure" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mi or self::mi][string-length(.)&gt;0 and translate(.,'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz','')=''][preceding-sibling::*[1][self::*[self::m:mi or self::mi] or self::*[self::m:mtext or self::mtext] or self::*[self::m:mo or self::mo]][contains('|sin|cos|tg|ctg|arcsin|arccos|arctg|arcctg|log|lg|ln|max|min|exp|lim|',concat('|',normalize-space(.),'|'))]]" priority="1969">
  <rtoken>
   <xsl:call-template name="russianFunctionArgument" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mi or self::mi][string-length(.)&gt;0 and translate(.,'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz','')=''][preceding-sibling::*[1][self::*[self::m:msub or self::msub] or self::*[self::m:msup or self::msup] or self::*[self::m:munder or self::munder]][*[1][self::*[self::m:mi or self::mi] or self::*[self::m:mtext or self::mtext] or self::*[self::m:mo or self::mo]][contains('|sin|cos|tg|ctg|arcsin|arccos|arctg|arcctg|log|lg|ln|max|min|exp|lim|',concat('|',normalize-space(.),'|'))]]]" priority="1968">
  <rtoken>
   <xsl:call-template name="russianFunctionArgument" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mi or self::mi][string-length(.)&gt;0 and translate(.,'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz','')=''][preceding-sibling::*[1][self::*[self::m:mo or self::mo]][contains('∠△⌒∥∈∉⊂⊄∩∪∖⇒⇐⇔∀∃',normalize-space(.))]]" priority="1967">
  <rtoken>
   <xsl:call-template name="russianFunctionArgument" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mo or self::mo][normalize-space(.)='∠' or normalize-space(.)='△' or normalize-space(.)='⌒'][following-sibling::*[1][self::*[self::m:mi or self::mi]]]" priority="1964">
  <rtoken>
   <xsl:call-template name="russianGeometryPrefix" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mo or self::mo][normalize-space(.)='∥' or normalize-space(.)='⊥' or normalize-space(.)='⟂' or normalize-space(.)='∼']" priority="1963">
  <rtoken>
   <xsl:call-template name="russianGeometryRelation" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mo or self::mo][contains('∈∉⊂⊄∩∪∖∅⇒⇐⇔∀∃',normalize-space(.))][string-length(normalize-space(.))=1]" priority="1962">
  <rtoken>
   <xsl:call-template name="russianSetOperator" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mo or self::mo][normalize-space(.)='⁢'][preceding-sibling::*[1][self::*[self::m:mfrac or self::mfrac]] or following-sibling::*[1][self::*[self::m:mfrac or self::mfrac]]]" priority="1961">
  <rtoken>
   <xsl:call-template name="russianSetOperator" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mfrac or self::mfrac]" priority="1">
  <rtoken>
   <xsl:call-template name="russianFraction" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mfenced or self::mfenced]" priority="1">
  <rtoken>
   <xsl:call-template name="russianFenced" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mrow or self::mrow][*[1][self::*[self::m:mo or self::mo] and (normalize-space(.)='[' or normalize-space(.)='⟨' or normalize-space(.)='&lt;')]][*[last()][self::*[self::m:mo or self::mo] and (normalize-space(.)=']' or normalize-space(.)='⟩' or normalize-space(.)='&gt;')]]/*[self::m:mo or self::mo][1]" priority="1943">
  <rtoken>
   <xsl:call-template name="russianRecognizedBracket" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mrow or self::mrow][*[1][self::*[self::m:mo or self::mo] and (normalize-space(.)='[' or normalize-space(.)='⟨' or normalize-space(.)='&lt;')]][*[last()][self::*[self::m:mo or self::mo] and (normalize-space(.)=']' or normalize-space(.)='⟩' or normalize-space(.)='&gt;')]]/*[self::m:mo or self::mo][last()]" priority="1942">
  <rtoken>
   <xsl:call-template name="russianRecognizedBracket" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:msub or self::msub][count(*)=2][*[2][self::*[self::m:mo or self::mo] and string-length(normalize-space(.))&gt;0 and translate(normalize-space(.),'~_*+^-−―¯′∗×○□ˇ→⟶←⟵','')='']]" priority="1935">
  <rtoken>
   <xsl:call-template name="russianMark" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:msup or self::msup][count(*)=2][*[2][self::*[self::m:mo or self::mo] and string-length(normalize-space(.))&gt;0 and translate(normalize-space(.),'~_*+^-−―¯′∗×○□ˇ→⟶←⟵','')='']]" priority="1934">
  <rtoken>
   <xsl:call-template name="russianMark" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:msub or self::msub][count(*)=2][*[2][self::*[self::m:mo or self::mo] or self::*[self::m:mi or self::mi]][normalize-space(.)='∞']]" priority="1933">
  <rtoken>
   <xsl:call-template name="russianIntegerStructure" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:msup or self::msup][count(*)=2][*[2][self::*[self::m:mo or self::mo] or self::*[self::m:mi or self::mi]][normalize-space(.)='∞']]" priority="1932">
  <rtoken>
   <xsl:call-template name="russianIntegerStructure" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:msub or self::msub][count(*)=2][*[2][self::*[self::m:mn or self::mn] and string-length(.)&gt;0 and translate(.,'0123456789','')='']]" priority="1931">
  <rtoken>
   <xsl:call-template name="russianIntegerStructure" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:msup or self::msup][count(*)=2][*[2][self::*[self::m:mn or self::mn] and string-length(.)&gt;0 and translate(.,'0123456789','')='']]" priority="1930">
  <rtoken>
   <xsl:call-template name="russianIntegerStructure" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mroot or self::mroot][count(*)=2][*[2][self::*[self::m:mn or self::mn] and string-length(.)&gt;0 and translate(.,'0123456789','')='']]" priority="1922">
  <rtoken>
   <xsl:call-template name="russianIntegerStructure" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:munder or self::munder][count(*)=2][*[2][self::*[self::m:mo or self::mo]]]" priority="1918">
  <rtoken>
   <xsl:call-template name="russianMark" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mover or self::mover][count(*)=2][*[2][self::*[self::m:mo or self::mo]]]" priority="1917">
  <rtoken>
   <xsl:call-template name="russianMark" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mmultiscripts or self::mmultiscripts]" priority="1">
  <rtoken>
   <xsl:call-template name="russianMultiscripts" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mstack or self::mstack]" priority="1">
  <rtoken>
   <xsl:call-template name="russianMathStack" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mlongdiv or self::mlongdiv]" priority="1">
  <rtoken>
   <xsl:call-template name="russianLongDivision" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mtable or self::mtable][@data-braille-layout='column-arithmetic' or @data-braille-layout='long-division' or contains(@intent,':column-arithmetic') or contains(@intent,':long-division')]/*[self::m:mtr or self::mtr][position()&gt;1]//*[self::m:mn or self::mn][string-length(.)&gt;0 and translate(.,'0123456789','')='']" priority="1844">
  <rtoken>
   <xsl:call-template name="russianContinuedNumber" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mstack or self::mstack]/*[position()&gt;1]//*[self::m:mn or self::mn][string-length(.)&gt;0 and translate(.,'0123456789','')='']" priority="1843">
  <rtoken>
   <xsl:call-template name="russianContinuedNumber" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mlongdiv or self::mlongdiv]/*[position()&gt;3]//*[self::m:mn or self::mn][string-length(.)&gt;0 and translate(.,'0123456789','')='']" priority="1842">
  <rtoken>
   <xsl:call-template name="russianContinuedNumber" />
  </rtoken>
 </xsl:template>
 <xsl:template match="*[self::m:mlongdiv or self::mlongdiv]/*[self::m:mstack or self::mstack]/*[position()&gt;1]//*[self::m:mn or self::mn][string-length(.)&gt;0 and translate(.,'0123456789','')='']" priority="1841">
  <rtoken>
   <xsl:call-template name="russianContinuedNumber" />
  </rtoken>
 </xsl:template>
</xsl:stylesheet>
