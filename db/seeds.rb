AdminUser.find_or_create_by!(email: "admin@example.com") do |admin|
	admin.password = "password123"
	admin.password_confirmation = "password123"
end

provinces_data = [
	{ code: "AB", name: "Alberta", gst_rate: 0.05, pst_rate: 0.0, hst_rate: 0.0 },
	{ code: "BC", name: "British Columbia", gst_rate: 0.05, pst_rate: 0.07, hst_rate: 0.0 },
	{ code: "MB", name: "Manitoba", gst_rate: 0.05, pst_rate: 0.07, hst_rate: 0.0 },
	{ code: "NB", name: "New Brunswick", gst_rate: 0.0, pst_rate: 0.0, hst_rate: 0.15 },
	{ code: "NL", name: "Newfoundland and Labrador", gst_rate: 0.0, pst_rate: 0.0, hst_rate: 0.15 },
	{ code: "NS", name: "Nova Scotia", gst_rate: 0.0, pst_rate: 0.0, hst_rate: 0.15 },
	{ code: "NT", name: "Northwest Territories", gst_rate: 0.05, pst_rate: 0.0, hst_rate: 0.0 },
	{ code: "NU", name: "Nunavut", gst_rate: 0.05, pst_rate: 0.0, hst_rate: 0.0 },
	{ code: "ON", name: "Ontario", gst_rate: 0.0, pst_rate: 0.0, hst_rate: 0.13 },
	{ code: "PE", name: "Prince Edward Island", gst_rate: 0.0, pst_rate: 0.0, hst_rate: 0.15 },
	{ code: "QC", name: "Quebec", gst_rate: 0.05, pst_rate: 0.09975, hst_rate: 0.0 },
	{ code: "SK", name: "Saskatchewan", gst_rate: 0.05, pst_rate: 0.06, hst_rate: 0.0 },
	{ code: "YT", name: "Yukon", gst_rate: 0.05, pst_rate: 0.0, hst_rate: 0.0 }
]

provinces_data.each do |attributes|
	province = Province.find_or_initialize_by(code: attributes[:code])
	province.update!(attributes)
end

[
	{
		key: "about",
		title: "About Street Golf",
		body: "Street Golf is a Winnipeg-based independent lifestyle brand founded in 2023. We create golf-inspired streetwear for golfers and streetwear fans who want premium pieces that blend modern urban style with golf culture.",
		published: true
	},
	{
		key: "contact",
		title: "Contact Us",
		body: "Email hello@streetgolf.ca or message @streetgolf on Instagram and TikTok. Customer support is available Monday to Friday, 10:00 AM to 6:00 PM Central Time.",
		published: true
	}
].each do |attributes|
	page = PageContent.find_or_initialize_by(key: attributes[:key])
	page.update!(attributes)
end

categories = {
	"Beanies" => "beanies",
	"Hoodies" => "hoodies",
	"T-Shirts" => "t-shirts",
	"Outerwear" => "outerwear",
	"Accessories" => "accessories"
}

categories.each do |name, slug|
	Category.find_or_create_by!(slug: slug) { |category| category.name = name }
end

products = [
	{
		name: "Street Golf Core Beanie - Black",
		description: "Premium rib-knit beanie with embroidered Street Golf logo and all-season comfort.",
		sku: "SG-BEA-CORE-BLK",
		price: 44.99,
		stock_quantity: 40,
		category_slug: "beanies"
	},
	{
		name: "Street Golf Core Beanie - Forest",
		description: "Limited forest green beanie from the Core drop, designed for course days and city nights.",
		sku: "SG-BEA-CORE-FST",
		price: 44.99,
		stock_quantity: 32,
		category_slug: "beanies"
	},
	{
		name: "Street Golf Clubhouse Hoodie - Bone",
		description: "Heavyweight brushed fleece hoodie with oversized fit and tonal front logo.",
		sku: "SG-HOD-CLUB-BON",
		price: 109.99,
		stock_quantity: 20,
		category_slug: "hoodies"
	},
	{
		name: "Street Golf Fairway Hoodie - Coal",
		description: "Midweight cotton-blend hoodie featuring Fairway back print and ribbed cuffs.",
		sku: "SG-HOD-FAIR-COAL",
		price: 99.99,
		stock_quantity: 24,
		category_slug: "hoodies"
	},
	{
		name: "Street Golf Tee - White",
		description: "Classic 230gsm cotton tee with relaxed cut and signature chest mark.",
		sku: "SG-TEE-CORE-WHT",
		price: 54.99,
		stock_quantity: 50,
		category_slug: "t-shirts"
	},
	{
		name: "Street Golf Tee - Vintage Black",
		description: "Garment-dyed tee with soft handfeel and minimal back print inspired by muni golf culture.",
		sku: "SG-TEE-VTG-BLK",
		price: 59.99,
		stock_quantity: 42,
		category_slug: "t-shirts"
	},
	{
		name: "Street Golf Windbreaker - Sand",
		description: "Lightweight shell jacket with mesh lining and adjustable hem for unpredictable weather.",
		sku: "SG-OUT-WIND-SND",
		price: 129.99,
		stock_quantity: 16,
		category_slug: "outerwear"
	},
	{
		name: "Street Golf Coach Jacket - Navy",
		description: "Matte nylon coach jacket with snap front and subtle sleeve logo detail.",
		sku: "SG-OUT-COACH-NVY",
		price: 139.99,
		stock_quantity: 14,
		category_slug: "outerwear"
	},
	{
		name: "Street Golf Crew Sock 2-Pack",
		description: "Ribbed performance socks with reinforced heel and toe, built for all-day wear.",
		sku: "SG-ACC-SOCK-2PK",
		price: 24.99,
		stock_quantity: 60,
		category_slug: "accessories"
	},
	{
		name: "Street Golf Canvas Tote",
		description: "Durable everyday tote for range sessions, city errands, and weekend travel.",
		sku: "SG-ACC-TOTE-CNV",
		price: 34.99,
		stock_quantity: 28,
		category_slug: "accessories"
	}
]

products.each do |item|
	category = Category.find_by!(slug: item[:category_slug])
	product = Product.find_or_initialize_by(sku: item[:sku])
	product.update!(
		name: item[:name],
		description: item[:description],
		price: item[:price],
		stock_quantity: item[:stock_quantity],
		active: true,
		category: category
	)
end

active_skus = products.map { |item| item[:sku] }
Product.where.not(sku: active_skus).update_all(active: false)