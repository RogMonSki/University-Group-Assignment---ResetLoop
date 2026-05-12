# Style guides

We employ three different style guides across this project, covering the various technologies we utilise:
- Airbnb Javascript [style guide](style/js_style.md).
- Ruby Rubocop [style guide](style/ruby_style.md). 
- Rails Rubocop [style guide](style/ruby_style.md)

For Rails and Ruby, we chose the Rubocop style guides for their native integration with the parent tool, RuboCop. This makes for an easy CI/CD pipeline to enforce code quality and consistency, making it easier to maintain and improving readability. The rich guide and documentation also serves as a good basis, allowing developers to quickly refer to the style guide and implement it in their code. On the other hand, the Javascript standard was chosen 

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
