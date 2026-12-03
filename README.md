# jomadu.github.io

Max Dunn's site: a short homepage and a blog. Built with Jekyll on GitHub Pages.

- `/blog/posts/<slug>/`: every post, standalone or part of a series (`_posts/YYYY-MM-DD-<slug>.md`).
- `/blog/series/<slug>/`: a series index (`_data/series.yml` plus a page in `blog/series/`).
- `/blog/deep-dives/<slug>/`: deep dives (`_deep_dives/<slug>.md`), listed on `/blog/deep-dives/` and under "Going deeper" on their series page. They stay out of the post list and RSS.

Posts dated in the future stay hidden until their date; a daily GitHub Actions run publishes them.

Preview locally with Docker: `./preview.sh` (add `--future` to see scheduled posts), then open http://localhost:4000.
