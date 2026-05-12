# Security 

## Brakeman output

```shell
== Brakeman Report ==

Application Path: /home/sezz/GenesysProject
Rails Version: 8.0.2.1
Brakeman Version: 7.1.0
Scan Date: 2025-12-12 16:00:48 +0000
Duration: 3.009987631 seconds
Checks Run: BasicAuth, BasicAuthTimingAttack, CSRFTokenForgeryCVE, ContentTag, CookieSerialization, CreateWith, CrossSiteScripting, DefaultRoutes, Deserialize, DetailedExceptions, DigestDoS, DynamicFinders, EOLRails, EOLRuby, EscapeFunction, Evaluation, Execute, FileAccess, FileDisclosure, FilterSkipping, ForgerySetting, HeaderDoS, I18nXSS, JRubyXML, JSONEncoding, JSONEntityEscape, JSONParsing, LinkTo, LinkToHref, MailTo, MassAssignment, MimeTypeDoS, ModelAttrAccessible, Mode
lAttributes, ModelSerialize, NestedAttributes, NestedAttributesBypass, NumberToCurrency, PageCachingCVE, Pathname, PermitAttributes, QuoteTableName, Ransack, Re
direct, RegexDoS, Render, RenderDoS, RenderInline, ResponseSplitting, RouteDoS, SQL, SQLCVEs, SSLVerify, SafeBufferManipulation, SanitizeConfigCve, SanitizeMeth
ods, SelectTag, SelectVulnerability, Send, SendFile, SessionManipulation, SessionSettings, SimpleFormat, SingleQuotes, SkipBeforeFilter, SprocketsPathTraversal,
 StripTags, SymbolDoSCVE, TemplateInjection, TranslateBug, UnsafeReflection, UnsafeReflectionMethods, ValidationRegex, VerbConfusion, WeakRSAKey, WithoutProtect
ion, XMLDoS, YAMLParsing

== Overview ==

Controllers: 13
Models: 11
Templates: 40
Errors: 0
Security Warnings: 0
Ignored Warnings: 3

== Warning Types ==


No warnings found
```

Some warnings are ignored, see [brakeman.ignore](../config/brakeman.ignore)

## Bundler audit output

```shell
No vulnerabilities found
```