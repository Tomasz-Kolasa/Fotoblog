FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# install Postman CLI
RUN curl -o- "https://dl-cli.pstmn.io/install/linux64.sh" | sh

ENV PATH="/root/.local/bin:${PATH}"

WORKDIR /app

#  copy both Postman folders from the root directory of the repository
COPY .postman ./.postman
COPY postman ./postman

RUN mkdir -p /app/postman/test_report

CMD ["sh", "-c", "postman collection run \"./postman/collections/Fotoblog API\" \
    -e ./postman/environments/TEST.environment.yaml \
    #-d ./postman/data/auth_test_data.json \
    --env-var \"validUsername=$CI_VALID_USERNAME\" \
    --env-var \"validPwd=$CI_VALID_PASSWORD\" \
    --env-var \"SuperuserName=$AUTH_FIRST_TIME_LOGIN_CREDS_LOGIN\" \
    --env-var \"SuperuserPwd=$AUTH_FIRST_TIME_LOGIN_CREDS_PASSWORD\" \
    --reporters cli > ./postman/test_report/postman_report.txt"]