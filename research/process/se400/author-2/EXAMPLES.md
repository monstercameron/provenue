# Five 2026 calculations

Each example uses one qualifying business and actual earnings. Profit and wages
are in dollars. Take 92.35% of profit exactly. If the result is below $400,
the tax is zero. Otherwise apply 12.4% to the earnings up to the unused
$184,500 Social Security base, and 2.9% to all the earnings. Round the sum
to cents once.

1. **$433.13 profit, $0 wages — $0.00.** Net earnings are
   $433.13 × 1847/2000 = $399.995555. That is below $400, so both
   taxable bases are zero. Net earnings at the next cent of profit exceed
   $400. Since net earnings increase strictly with profit, $433.13 is the
   largest untaxed profit. This remains the cutoff for every nonnegative
   wage input in this ordinary case, since Medicare has no wage cap.
2. **$433.14 profit, $0 wages — $61.20.** Net earnings are
   $433.14 × 1847/2000 = $400.00479. Both bases equal that amount. Social
   Security is $49.60059396 and Medicare is $11.60013891. The sum is
   $61.20073287, which rounds to $61.20. The $433.13 calculation shows why
   this is the smallest profit taxed in the ordinary case.
3. **$1,000.00 profit, $0 wages — $141.30.** The deduction is $76.50, leaving
   $923.50. Both bases are $923.50. Social Security is $114.514 and Medicare
   is $26.7815. The sum is $141.2955, which rounds to $141.30.
4. **$1,000.00 profit, $190,000.00 wages — $26.78.** Earnings remain $923.50.
   Wages exceed $184,500 so the unused Social Security base and the Social
   Security tax are zero. Medicare applies to $923.50, giving $26.7815,
   which rounds to $26.78.
5. **$100,000.15 profit, $184,449.99 wages — $2,684.36.** Net earnings are
   $92,350.138525. Wages leave $50.01 for Social Security, which gives
   $6.20124. Medicare gives $2,678.154017225. The sum is $2,684.355257225,
   which rounds to $2,684.36. Rounding the parts separately would give
   $6.20 + $2,678.15 = $2,684.35.

In cents, the ordinary profit boundary is the first integer profit whose
product with 1847 is at least 40,000 × 2000 = 80,000,000. The consecutive
products are 43,313 × 1847 = 79,999,111 and 43,314 × 1847 = 80,000,958.
