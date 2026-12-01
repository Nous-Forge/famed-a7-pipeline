# What the development runs cost

I measured tokens (small pieces of text that an AI service reads or writes).
I count each request once: new input, saved text written, saved text read again, and new output.
Dollars use list prices (published rates); I pay a flat subscription.
M means million.
All dates are in 2026, and all times use Pacific Time.

I first used separate coding workers assigned through a job list.
Later, planning agents started a coding worker for each job.
The earlier workers used 151.1M tokens, 26.8% of the earlier total.

## Cost over time

| Run | Window, Pacific Time | Hours | Separate coding workers | Workers started by planning agents | Planning conversations | Planning share | Total | Per hour | Published price |
|---|---|---|---|---|---|---|---|---|---|
| First run | 11-25 17:31 to 20:15 | 2.73 | 45.9M | 33.6M | 89.3M | 53% | 168.7M | 61.8M | $80.11 |
| Second run | 11-26 01:35 to 03:03 | 1.47 | 44.3M | 17.3M | 86.1M | 58% | 147.6M | 100.4M | $101.74 |
| Third run | 11-26 03:40 to 14:58 | 11.30 | 61.0M | 4.6M | 182.0M | 73% | 247.6M | 21.9M | $135.47 |
| Between runs | 11-26 14:58 to 11-28 00:28 | 33.50 | 0.0M | 55.7M | 412.3M | 88% | 468.0M | 14.0M | $207.22 |
| Later run | 11-28 00:28 to 11-29 03:59 | 27.53 | 0.0M | 617.6M | 898.1M | 59% | 1515.7M | 55.1M | $720.99 |
| First three runs | | 15.50 | 151.1M | 55.4M | 357.4M | 63% | 563.9M | 36.4M | $317.32 |

## Comparing three counting methods

The earlier runs have three counts.
The final total uses method C.
The table compares planning conversations and their workers; it leaves out the separate coding workers.

| Window | Method C | Method A | Method B |
|---|---|---|---|
| First run | 122,858,231 | 122,805,153 | 122,858,231 |
| Second run | 103,342,065 | 103,102,632 | 103,342,065 |
| Third run | 186,621,501 | 186,621,501 | 186,621,501 |
| Between runs | 468,042,900 | 468,042,900 | 468,042,900 |
| Later run | 1,515,690,725 | unfinished | unfinished |

## Which roles used the most

These rows include each agent's workers.
I use plain role names here; the [full measurements](NUMBERS.json) keep the original names.

| Agent role | Tokens | Share |
|---|---|---|
| Main code-planning agent | 733.4M | 48% |
| Progress-reporting agent | 237.0M | 16% |
| Main work-review agent | 148.5M | 10% |
| Main website agent | 125.5M | 8% |
| Second code-planning agent | 66.1M | 4% |
| Second design agent | 40.2M | 3% |
| Second work-review agent | 28.9M | 2% |
| Main coordination agent | 27.2M | 2% |
| Second website agent | 24.8M | 2% |
| Main design agent | 23.6M | 2% |
| Second coordination agent | 17.4M | 1% |
| Studio-support agent | 16.5M | 1% |

## What the agents spent time on

| Kind | Tokens | Share |
|---|---|---|
| Workers doing one assigned job | 617.6M | 41% |
| Messages between agents | 323.5M | 21% |
| Replies to me | 302.5M | 20% |
| Background work | 180.7M | 12% |
| Work started by automatic notices | 88.7M | 6% |
| Repeated work | 2.1M | 0% |
| Regular scheduled work | 0.4M | 0% |
| Other scheduled work | 0.2M | 0% |

## Earlier snapshots of the later run

The [earlier measurement](NUMBERS-cut-2251.json) stops at 22:51 on November 28, before a later 30-minute recheck.
It gives 8,597,983 tokens per item (-5.5%) and $3.78 per item (-26.1%).
At that time, the main code-planning agent used 711.1M tokens (56%).
Messages between agents used 272.0M (22%).
The final measurement gives that planning agent 733.4M (48%).

Count B (another name for method B) measured the text types at 22:00, earlier than that snapshot.
Cache read (reading earlier conversation text again) used 1139.3M tokens (97%).
Saving text for later reuse used 30.5M; new input used 0.0M; new output used 5.6M.
The output share rounds to 0.5%.

## How I read these results

The later run lasted 27.53 hours, from November 28 at 00:28 to November 29 at 03:59.
My [main comparison](../../README.md#what-it-cost) uses the final totals.
The earlier jobs and later code changes differ in size, so the per-item comparison has that limit.
The final rate is $26.19 per hour at published rates.
My subscription's weekly allowance also limits how long I can work.

My handed-in answers keep 55.0M per hour and 9,095,923 per earlier item.
The rounded measurements here and in the main comparison give 55.1M and 9,095,924.
The handed-in answers attach the 97% figure to 22:51; the text-type count belongs to 22:00.
They also claim that my subscription supports this work without establishing its weekly capacity.
These costs cover one AI service.
The later November 29 sample also used another service, whose usage these totals exclude.
