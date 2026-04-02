stripe_secret_key = ENV["STRIPE_SECRET_KEY"]

if stripe_secret_key.present? && !Rails.env.production? && stripe_secret_key.start_with?("sk_live_")
	raise "Live Stripe key detected in non-production. Use Stripe test keys (sk_test_...) for local development."
end

Stripe.api_key = stripe_secret_key
