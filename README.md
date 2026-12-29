# Software Cost for Redmine

A wiki macro that says what an online tool costs for the people of your project, with the maker's page and the day on which the price was seen there. For the page where your team weighs one tool against another, or keeps a list of what it pays for.

```
{{software_cost(calendly)}}
```

> **Calendly: $120 a month, or $1,200 for a year at once** (10 people, Standard) [calendly.com](https://calendly.com/pricing) seen 12/27/2026, [how it adds up](https://skiptherest.com/tools/calendly?people=10)

- Without a number it counts the members of the project, so the price follows your team.
- `{{software_cost(calendly, people=12)}}` takes the number you give.
- `{{software_cost(calendly, acuity-scheduling, booksy)}}` makes a table of up to six tools.

It works in wiki pages, issues, comments and wherever else Redmine formats text.

## Install

```sh
cd /path/to/redmine
git clone https://github.com/LaunchYay/redmine_software_cost plugins/redmine_software_cost
```

Restart Redmine. There is no migration, no setting and no key. It is tested on Redmine 5.1, 6.1 and 7.0.

## The names of the tools

Use the name in the address of a tool's page at [skiptherest.com](https://skiptherest.com), such as `acuity-scheduling`. The ordinary name mostly works too. When several tools share it, the macro names the ones to choose from.

The prices are for small teams that buy online. A tool that only gives a price on request has none here.

## What it sends

Your Redmine server asks `https://skiptherest.com/api/cost` for the name of the tool and the number of people. It sends nothing else: no address of your Redmine, no project, no user. The browser of the reader asks nobody. An answer is kept for 24 hours in the cache of Redmine. When there is no answer within a few seconds, the page says so and is shown as usual.

The API is free and needs no key. It is described at [skiptherest.com/api](https://skiptherest.com/api).

## Remove

Delete the folder `plugins/redmine_software_cost` and restart Redmine.

---

Made by [Skip The Rest](https://skiptherest.com), which compares online software for small teams. MIT licence.
