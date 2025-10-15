# README

## Introduction
Our team is creating an application for the Texas A&M Young Americans for Freedom organization. This applicationo will enable each member to keep track of their individual participation in the organizations events and communicate with other members of the organization.

## Requirements
* Ruby - 3.4.5 
* Rails - 6.1.2 
* Ruby Gems - Listed in Gemfile 
* PostgreSQL - 17.6 
* Nodejs - v22.20.0 
* Yarn - 1.22.22 

## External Dependencies
* Docker - Download latest version at https://www.docker.com/products/docker-desktop
* Heroku CLI - Download latest version at https://devcenter.heroku.com/articles/heroku-cli
* Git - Downloat latest version at https://git-scm.com/book/en/v2/Getting-Started-Installing-Gi
## Installation
Download this code repository by using git:
```
git clone https://github.com/langzil/501-Freedom_to_Heroku
```
## Tests
An RSpec test suite is available and can be ran using:
```
rspec spec
```
## Execute Code
Run the following code in Powershell if using windows or the terminal using Linux/Mac

```
cd project folder
```
```
docker run --rm -it --volume "$(pwd):/rails_app" -e DATABASE_USER=test_app -e DATABASE_PASSWORD=test_password -p 3000:3000 paulinewade/csce431:fa25
```
```
cd rails_app
```

Install the app
```
bundle install && rails webpacker:install && rails db:create && db:migrate
```

Setup the app for seeds
```
rails db:seed
```

Run the app 
```
rails server --binding:0.0.0.0
```
The application can be seen using a browser and navigating to http://localhost:3000/

## Environment Variables/Files
Google OAuth2 support requires two keys to function as intended: Client ID and Client Secret

Create a new file called application.yml in the /config folder and add the following lines:

GOOGLE_OAUTH_CLIENT_ID: 'YOUR_GOOGLE_OAUTH_CLIENT_ID_HERE'

GOOGLE_OAUTH_CLIENT_SECRET: 'YOUR_GOOGLE_OAUTH_CLIENT_SECRET_HERE'

## Deployment
Setup a Heroku account: https://signup.heroku.com/

From the heroku dashboard select New -> Create New Pipline

Name the pipeline, and link the respective git repo to the pipline

Our application does not need any extra options, so select Enable Review Apps right away

Click New app under review apps, and link your test branch from your repo

Under staging app, select Create new app and link your main branch from your repo

To add enviornment variables to enable google oauth2 functionality, head over to the settings tab on the pipeline dashboard

Scroll down until Reveal config vars

Add both your client id and your secret id, with fields GOOGLE_OAUTH_CLIENT_ID and GOOGLE_OAUTH_CLIENT_SECRET respectively

Now once your pipeline has built the apps, select Open app to open the app

With the staging app, if you would like to move the app to production, click the two up and down arrows and select Move to production

And now your application is setup and in production mode!

## CI/CD
For continuous development, we set up Heroku to automatically deploy our apps when their respective github branches are updated.

Review app: test branch

Production app: main branch

For continuous integration, we set up a Github action to run our specs, security checks, linter, etc. after every push or pull-request. This allows us to automatically ensure that our code is working as intended.

## References
Kevin Skoglund my GOAT.
https://www.linkedin.com/learning/complete-guide-to-ruby/interactive-ruby-shell-irb?u=74650722

## Support
Us!

# 501-Freedom_to_Heroku
Since the original CSCE431 repo doesn't allow for 3rd party applications, 501 Freedom is using this repo to link to Heroku if needed.

