# Style guides

We employ three different style guides across this project, covering the various technologies we utilise:
- Airbnb Javascript [style guide](style/js_style.md).
- Ruby Rubocop [style guide](style/ruby_style.md). 
- Rails Rubocop [style guide](style/ruby_style.md)

For Rails and Ruby, we chose the Rubocop style guides for their native integration with the parent tool, RuboCop. This makes for an easy CI/CD pipeline to enforce code quality and consistency, making it easier to maintain and improving readability. The rich guide and documentation also serves as a good basis, allowing developers to quickly refer to the style guide and implement it in their code. On the other hand, the Javascript standard was chosen 

### Changes to Rubocop styling guides

Due to the requirememnts of our project, we have updated our Ruby on Rails style guide (alongside Rubocop) to ignore the following linting rules (see `.rubocop.yml`):
- `Metrics/BlockLength` & `Metrics/MethodLength`: A lot of our functionality (Charters, etc...) is shared between various features. This naturally makes certain methods or classes grow larger than the recommended size in the styling - something that can't really be avoided. Updating this functionality just to satisfy a linter can actually increase complexity and make the code less readable, so we chose to ignore these rules. 
- `SkipsModelValidations`: 
- `BulkChangeTable`, `ReversibleMigration` and `NotNullColumn`: Due to the shared functionality, we found that our pace of development for certain features was quite fast. We felt that the final state of the schema mattered more than the sizing of changes - we valued rapid development for features. These rules allow us to make large changes to the schema rapidly, without needing to make sure that migrations are reversible.
- `Style/Documentation`: This only applies to certain classes. If we add documentation to classes such as User, which are self explanatory, we add noise and waste development time on maintaining documentation. We believe classes should be written in such a way so that they can be understood with minimal documentation. 

# Linting

### Rubocop (Ruby and Rails)

Make sure your gems are up to date:
```bash
bundle install
```

Then simply run  
```bash
rubocop
```

### Eslint (Javascript)

Ensure the npm packages are installed, using either `yarn` or `npm`. From the project root, run:
```bash
npm i 
```
or if using yarn
```bash
yarn
```

To run a lint without applying any changes, run:
```bash
npm run lint 
```
or for yarn
```bash
yarn lint
```

To allow eslint to force apply changes, use:
```bash
npm run lint:fix # or yarn lint:fix
```
