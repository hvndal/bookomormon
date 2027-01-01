# Prices by country

| Tier | Countries | Who | Full unlock and casserole |
|---|---|---|---|
| 1 | 68 | High income | US$4.99 |
| 2 | 54 | Upper middle income | US$2.49 |
| 3 | 53 | Lower middle and low income | US$1.49 |

Supporter tiers ($99.99 and $499.99) keep Apple's automatic prices.

Income groups are the World Bank's (Taiwan, Anguilla, Montserrat and Kosovo were assigned by hand). The full list is `store/pricing.csv`.

## Set it in App Store Connect

1. Open the in-app purchase `unlock.full` > Price Schedule > Add Pricing.
2. Base country: United States, price US$4.99. Apple fills in every other country.
3. Before saving, change the price for each tier 2 and tier 3 country to the local amount closest to US$2.49 or US$1.49.
4. Repeat for `tip.casserole`.

Countries you set by hand no longer follow Apple's exchange-rate updates, so check them about once a year.

## Tier 2

Albania, Algeria, Argentina, Armenia, Azerbaijan, Belarus, Belize, Bosnia and Herzegovina, Botswana, Brazil, Cape Verde, China mainland, Colombia, Dominica, Dominican Republic, Ecuador, El Salvador, Fiji, Gabon, Georgia, Grenada, Guatemala, Indonesia, Iraq, Jamaica, Jordan, Kazakhstan, Kosovo, Libya, Malaysia, Maldives, Mauritius, Mexico, Micronesia, Moldova, Mongolia, Montenegro, Montserrat, North Macedonia, Paraguay, Peru, Philippines, Serbia, South Africa, Sri Lanka, St. Lucia, St. Vincent and the Grenadines, Suriname, Thailand, Tonga, Turkmenistan, Türkiye, Ukraine, Vietnam

## Tier 3

Afghanistan, Angola, Benin, Bhutan, Bolivia, Burkina Faso, Cambodia, Cameroon, Chad, Congo, Democratic Republic of the, Congo, Republic of the, Cote d’Ivoire, Egypt, Eswatini, Gambia, Ghana, Guinea-Bissau, Honduras, India, Kenya, Kyrgyzstan, Laos, Lebanon, Liberia, Madagascar, Malawi, Mali, Mauritania, Morocco, Mozambique, Myanmar, Namibia, Nepal, Nicaragua, Niger, Nigeria, Pakistan, Papua New Guinea, Rwanda, Sao Tome and Principe, Senegal, Sierra Leone, Solomon Islands, Tajikistan, Tanzania, Tunisia, Uganda, Uzbekistan, Vanuatu, Venezuela, Yemen, Zambia, Zimbabwe
