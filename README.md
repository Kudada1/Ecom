# Street Golf Rails Store
# E-commerce application built with Ruby on Rails

## Prerequisites
- Ruby 3.4.7
- Rails 8.1.x
- PostgreSQL running locally
- Node and Yarn

## Local Setup
1. Install Ruby gems:
	- `bundle install`
2. Install JS/CSS dependencies:
	- `yarn install`
3. Configure Stripe environment variables (test keys only):
	- `export STRIPE_SECRET_KEY=sk_test_...`
	- `export STRIPE_PUBLISHABLE_KEY=pk_test_...`
	- `export STRIPE_STATEMENT_DESCRIPTOR=STREETGOLF`
	- `export STRIPE_CURRENCY=cad`
4. Verify Stripe env quickly:
	- `bin/verify_stripe_env`
5. Prepare database and seed:
	- `bin/rails db:prepare`
	- `bin/rails db:seed`
6. Start development server:
	- `bin/dev`

## Checkout + Payment Flow
1. Add products to cart.
2. Go to cart and click checkout.
3. Enter/select shipping address and province.
4. Place order and continue to Stripe Checkout.
5. Use Stripe test card `4242 4242 4242 4242` with any future expiry/CVC.
6. On success, order is marked as paid and Stripe IDs are saved on the order/payment records.

## Test/Lint
- `bin/rails test`
- `bin/rubocop`

## Security Notes
- Never commit Stripe keys.
- Use test keys (`pk_test_`, `sk_test_`) for local development.
- Production should use live keys only in production environment variables.
