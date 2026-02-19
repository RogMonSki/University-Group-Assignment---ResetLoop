# Project
Our project aims to help people achieve healthy habits and reach fitness goals by eliminating the most common friction points experienced by people across the population.

Habits made achievable by replacing invasive data-tracking with low-friction social confirmation. Our “Reset Mechanic" reframes failure, turning guilt into a positive, structured plan to get back on track.

The biggest problems people face when it comes to taking care of their health, fitness, and wellbeing can be boiled down to 3 main points. Lack of time, lack of accountability and lack of consistency. 

Large surveys and reviews consistently show that lack of time, lack of motivation, and insufficient social support are among the most frequently reported barriers to being physically active (Yarmohammadi et al., 2019; Cavallini et al., 2020; CDC, 2025).

Our target customers are individuals who care about their health and wellbeing but struggle to stay consistent due to time constraints, lack of motivation, or accountability. They value personal growth and want to live healthier, more balanced lives, but need support in building lasting habits. Busy professionals who work long hours, health-conscious individuals in transition - needing help with maintaining consistency and young adults building routines and beginning to form long-term habits around health and wellbeing.

Yarmohammadi, S., et al. (2019). A systematic review of barriers and motivators to physical activity in adults. International Journal of Behavioral Nutrition and Physical Activity. https://doi.org/10.4178/epih.e2019049


[Deployed Project](team06.demo1.genesys.shefcompsci.org.uk)

## Install

### Clone the repository

```shell
git clone git@git.shefcompsci.org.uk:com4525-2025-26/team06/project.git
cd project
```

### Check your Ruby version

```shell
ruby -v
```

### Install dependencies

Using [Bundler](https://github.com/bundler/bundler) and [Yarn](https://github.com/yarnpkg/yarn):

```shell
bundle && yarn
```

### Initialise the database

```shell
rails db:create db:migrate db:seed
```

or alternatively

```shell
rails db:reset
```

## Serve

```shell
rails s
```

```shell
bin/shakapacker-dev-server
```

## Logins for testing

### Customer
- customer@example.com
- password12345

### Manager
- manager@example.com
- password12345

### Admin
- admin@example.com
- password12345

## Permissions
Permissions follow a hierarchy:
- Admins subsume managers
- Managers subsume customers

## Coding Standards

See [style.md](style.md)

## Security

### Brakeman output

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

Some warnings are ignored, see [brakeman.ignore](config/brakeman.ignore)


### Bundler audit output

```shell
No vulnerabilities found
```

## Extra notes
- Only logged in customers can leave reviews, this is visible on the homepage under testimonials.
