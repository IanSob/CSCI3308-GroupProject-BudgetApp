# Budget App - Flash Financial Savings

# Brief Application Description
Flash Financial Savings is a web application that helps users manage their personal finances by tracking income, savings, and expenses in one place. Users can organize their financial information and monitor their spending and savings.

# Contributors
- Saanvi Trivedi
- Ian Sobiech
- Akhil Sunkara
- Eesha Sivakumar
- David Pelphrey
- Abdul Hakeem

# Technology Stack Used
- Node.js
- Express.js
- JavaScript
- PostgreSQL
- pg-promise
- SQL
- HTML
- CSS
- Bootstrap
- Handlebars
- Docker
- Docker Compose
- npm
- Git
- GitHub

# Prerequisites to Run the Application
- Docker Desktop with Docker Compose to run the application containers.
- A configured .env file in the ProjectSourceCode directory containing the following environment variables:
    - POSTGRES_HOST
    - POSTGRES_PORT
    - POSTGRES_USER
    - POSTGRES_PASSWORD
    - POSTGRES_DB
    - SESSION_SECRET
- npm dependencies ('node_modules'), which can be installed using 'npm install' during the initial application setup.

Set the environment variable values according to your local configuration. Remember your database credentials and SESSION_SECRET when running
the application and tests.

# How to Run the Application Locally
1. Navigate to the 'ProjectSourceCode' directory.
2. Run the following command to start the application containers in detached mode:
   'docker compose up -d'
3. Open http://localhost:3000/ in your browser to access the application.

# How to Run the Tests
1. Make sure the Mocha and Chai testing dependencies are installed. If needed, run the following command:
    'npm install --save-dev --save-exact mocha@10.8.2 chai@4.5.0 chai-http@4.4.0'
2. Install the test dependencies in the local 'node_modules' directory by running:
    'docker compose -p lab10-tests -f docker-compose.test.yaml run --rm --no-deps tests npm ci'
3. Run the tests using:
    'docker compose -p lab10-tests -f docker-compose.test.yaml up --abort-on-container-exit --exit-code-from tests'
4. After the tests finish, stop the test containers using:
    'docker compose -p lab10-tests -f docker-compose.test.yaml down'
   To reset the volumes, add the '--volumes' flag:
    'docker compose -p lab10-tests -f docker-compose.test.yaml down --volumes'
5. If you use '--volumes', reinstall the test dependencies before running the tests again.

# Link to the Deployed Application
*** The application is still in development and has not been deployed yet. ***
