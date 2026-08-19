# SNAP Emergency Allotments: what the numbers show, and what they don't

In March 2023 the federal government ended SNAP Emergency Allotments (EA), the
extra food benefit that had been running since 2020.

Benefits going down is not a finding — that is what cancelling a benefit does.
What I ended up working on is that states did not all end EA at the same time,
and what that does to the estimate.

Data: USDA Food and Nutrition Administration, monthly state-level SNAP
participation and benefits, FY2020–FY2026.
Tools: R (tidyverse).

Short version:

- The national estimate is about 28% smaller than the real drop, because it
  averages in states that had already ended EA years earlier.
- I could recover each state's actual end date from the data alone, without
  looking up any policy documents.
- When I tried to find an effect on how many people stay in the program, my own
  check showed the result was not real.

---

## Getting the data usable

One Excel file per fiscal year, seven regional sheets each. Inside a sheet the
first column mixes four things: leftover header text, state names, monthly rows
like "Oct 2022", and Total rows.

I did not skip a fixed number of header rows, because the header depth is not
the same across sheets. Instead I matched month rows by pattern, carried state
names downward with `fill()`, and dropped everything else. Result: 53 areas ×
63 months.

Three territories had no data at all — they run a different program (NAP block
grants), not SNAP.

"Benefit per person" is total monthly SNAP spending in a state divided by the
number of participants. It is an average, not what any household actually
receives — real benefits depend on household size and income.

## Three strange numbers, three different answers

**Wyoming, Aug 2022: cost is negative.** −$1,250,130, with a normal number of
people. I checked the months around it and found no matching surplus, so the
money did not just move to another month. A negative benefit per person cannot
be real, so I dropped this row.

**Minnesota, Jul 2021: $702 per person.** Three times the normal level. But
August was $300, and the three months together added up to about the usual
amount. So the money was real, it just got recorded in the wrong month. This is
how monthly reporting works, not an error. I kept it.

**Hawaii and Alaska: over $500.** I first thought these were outliers. They are
not — the values stay high for many months in a row, and the legal maximum
benefit really is higher in these states.

This is why I did not use a rule like "drop everything above the 99th
percentile." That rule would have quietly deleted the high-cost states.

## Where to start the series

I plotted California first. EA started in March 2020 and the series went from
about $120 to $230 — but it took almost a year to get there.

That part cannot be used as a baseline. This method works by taking the trend
before the policy and extending it forward, to get a guess of what would have
happened without the policy. If the "trend" is a one-year climb, that guess goes
somewhere that makes no sense, and the estimated effect comes out far too large.

I set the start at February 2021, which leaves 25 months of stable baseline.

There is one more thing in that window. USDA raised the maximum SNAP allotment
by about 21% in October 2021 — a permanent step change, not a trend. A straight
line fitted through a step reads part of it as slope, which would make my
baseline too steep.

I checked by running the break search (described below) on the pre-2023 window
only. The estimates scatter from August 2021 to June 2022 with nothing
clustering at October 2021, so the increase does not show up as a break here.
That is probably because EA topped households up to the maximum allotment — when
the maximum rose, the EA supplement fell by roughly the same amount, so what
actually reached households did not jump. I am not certain that is the reason,
but the baseline does not look contaminated.

## First model, and why I did not stop there

Running the model on the national series gives a drop of **$61.81** per person.

Then I realised the question was not worth asking. Benefits go down when the
benefit is cancelled — that is arithmetic, not a finding. Estimating what would
have happened without the policy tells me nothing I did not already know.

So I looked for a version of the question that was not already answered. I
started by plotting six states separately, to see whether the drop looked the
same everywhere.

It did not. Montana, Idaho and Florida had already dropped back in 2021 — they
left EA early, which states were allowed to do. California and New York kept it
until March 2023. So did Texas, which cut against the story I had assumed, where
conservative states exit first.

That gave me something to work on: the national number was averaging together
states where the policy did something and states where it did nothing.

![](figures/03_placebo.png)

## Finding each state's real end date

Instead of looking up when each state exited, I estimated it from the data.

For each state I tried every possible month as the break, fit the model, and
recorded how far off the predictions were (residual sum of squares). The month
with the smallest error is the best guess. This is brute force, but there are
only about 50 candidate months, so trying all of them gives the exact answer and
never fails to converge.

I also recorded how much having a break improved the fit compared to just
fitting one straight line. This mattered — the search always returns some
answer, even for a state with no break at all.

![](figures/02_breaks.png)

Then I checked the estimates against the plots. States where the break helped a
lot (Wisconsin, California) had the line sitting right on a visible cliff.
States where it helped little (North Dakota, Guam) had it sitting on a random
spike. I set the cutoff at 0.35 from this.

It is not a perfect filter. Florida passed the cutoff but its estimated month is
clearly wrong — it landed on a spike, not on the real decline. The group is
right, the date is not.

Final split: 13 left early, 34 waited for the federal end, 6 too noisy to say.

One thing I did not expect: several states (California, Hawaii, Alaska) come out
at April rather than March. The last EA payment went out in March, so April is
the first month with none. The policy date and the date the data moves are one
month apart.

## Main result

Using only the 34 states that actually kept EA until the end:

![](figures/01_main.png)

| | Estimate |
|---|---|
| Trend before | +$1.91 per month |
| **Drop in March 2023** | **−$86.27** |
| Change in trend after | −$1.72 per month |

The trend after the policy is 1.91 − 1.72 ≈ **+$0.19** — basically flat.

The national estimate of −$61.81 is about 28% smaller. That gap is the point of
this project: when a policy takes effect at different times in different places,
pooling everything and using one break date pulls the estimate toward zero.

## How much of the $86 is actually EA?

The drop itself is not in question. What I cannot separate out is how much of
the $86 is EA and how much is other things happening in early 2023 — inflation,
the labour market, other pandemic programs ending.

One check: the 13 early-exit states were in the same country in the same month.
If those other things were driving the drop, they should show it too. Running
the same model on them gives **+$17.67** — no drop, opposite direction.

That positive number does not mean benefits went up there. Those states broke in
2021–2022, so forcing a break at March 2023 just makes the model use a level
shift to patch a badly fitted trend line. Its R² is 0.44, against 0.94 for the
other group. What matters is the direction, not the size.

**This is a weaker check than it looks.** The early-exit states are mostly rural
and smaller, with different economies. The same inflation would not hit both
groups by the same amount, so I cannot claim to have controlled for
macroeconomic conditions — there are no macroeconomic variables in the model at
all.

What it does show is that whatever produced an $86 cliff in one group left no
mark on the other in the same month. For that to be something other than EA, it
would have to hit only these 34 states and land exactly in March 2023.

The stronger argument is the date itself. It was fixed by federal legislation in
December 2022, applied to every remaining state at once, and had nothing to do
with what benefit levels were doing at the time.

## Where I was wrong first

Benefits going down is mechanical. Whether households *leave* the program is not
— that is a choice. So I ran the same model on participant counts.

I expected no immediate jump. SNAP recertification runs on 6–12 month cycles, so
anyone leaving because the benefit got smaller would leave months later. That is
what came out: no significant jump, but the trend changed by −96,474 people per
month, p < 0.001. Participation went from growing to shrinking.

Then I looked at the actual series. There is a much bigger collapse starting
around October 2025 — 4.6 million people over seven months, far larger than
anything near the 2023 break.

I cut the window at January 2025 and ran it again. The trend change drops to
−28,055 and is no longer significant (p = 0.06). The strong result was coming
from something 30 months after EA ended, which is too long a gap to be a delayed
response to it.

**So I did not find a participation effect.** The first model looked convincing
and it was not.

I do not know what happened in late 2025 and I have not tried to find out.

## What this does not show

- It measures benefit amounts, not food insecurity or health. The question I
  actually care about is what losing $86 a month does to a household, and that
  needs survey data I do not have here.
- The standard errors are probably too small. Months in a time series are not
  independent. I know corrections for this exist and I have not learned them
  yet, so I am reporting the uncorrected numbers rather than running something I
  could not explain. The coefficients are unaffected; treat the p-values as
  optimistic.
- The 34 states are added together into one series rather than modelled as a
  panel. That keeps the model simple but throws away variation between states.
- The start date came from looking at a plot. Someone else might pick a
  different month.
- The break estimates rely on a cutoff I set by eye. Florida shows it can get
  the date wrong.
- I thought about difference-in-differences, since the exit dates really are
  staggered. I did not do it. The current methods for staggered timing have
  weighting problems I cannot explain properly yet, and running something I do
  not understand seemed worse than not running it.

## Files

```
read&clean.R    parsing, data checks, cleaning
analysis.R      models
generate_figure.R       plots
```