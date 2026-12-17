# Bento OpenAPI

This repository publishes the OpenAPI 3.0 spec for Bento's public HTTP API.

- Spec: `bento-api.yaml`
- Guides: [Bento API reference](https://bentonow.com/docs/api/reference)
- API: [app.bentonow.com/api/v1/](https://app.bentonow.com/api/v1/)

For server requests, use HTTP Basic with your publishable key as the username and your secret key as the password. Browser push subscriptions, web configuration and open reporting work without a secret key.

## Check the specification

Run these commands from the repository root with Ruby 3.1 or later and Node.js 22.12 or later:

```
ruby scripts/check-operation-ids.rb
npx --yes @redocly/cli@2.94.0 lint --extends=spec bento-api.yaml
```

`scripts/expected-endpoints.txt` comes from Bento's Rails routes. Regenerate it from the application checkout when adding or removing operations:

```sh
RAILS_ENV=test bundle exec rails runner script/ci/public_api.rb > ../api/scripts/expected-endpoints.txt
```

The inventory counts a PUT alias and its matching PATCH action once. Each operation needs a unique `operationId` and a successful response.
