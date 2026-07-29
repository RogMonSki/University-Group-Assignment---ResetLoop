# Note
This project has been imported from GitLab and therefore certain details about the repository may not be accurate.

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

<br>

- customer2@example.com
- password12345

<br>

- resetuser@example.com
- password12345
> **Note**: this user is used for testing the reset mechanic.

<br>

- charteruser@example.com
- password12345
> **Note**: this user is used for testing the individual charter features.

<br>

- checkinuser@example.com
- password12345
> **Note**: this user is used for testing the checkin features.

To test group features, use any of the accounts above, create a group, and sign in as another to join it. 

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

## Automated Testing

```shell
rspec
```
>**Note**: performance tests are excluded by default.

```shell
# Run performance tests
rspec --tag benchmark:true
```

## Coding Standards

See [style.md](docs/style.md)

## Security

See [security.md](docs/security.md)

## Performance

See [performance.md](docs/performance.md)

## Extra notes
- Only logged in customers can leave reviews, this is visible on the homepage under testimonials.
