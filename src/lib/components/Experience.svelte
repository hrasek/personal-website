<script lang="ts">
	import experience from '../data/experience.json';
	import Publications from './Publications.svelte';
	import SectionHeading from './SectionHeading.svelte';

	const { jobs } = experience;
</script>

<section id="experience" class="section band" aria-labelledby="experience-title">
	<div class="container">
		<SectionHeading id="experience-title" eyebrow="03 — Experience" title="Where I have worked" />

		<ol class="timeline">
			{#each jobs as job (job.role)}
				<li>
					<p class="period">{job.period}</p>
					<div>
						<h3>{job.role}</h3>
						<p class="muted">{job.organization} · {job.details}</p>
						{#if 'recommendation' in job && job.recommendation}
							<div class="recommendation">
								<figure>
									<blockquote>
										<p>{job.recommendation.excerpt}</p>
									</blockquote>
									<figcaption>
										{job.recommendation.author},
										<span class="muted">{job.recommendation.role}</span>
									</figcaption>
								</figure>
								<details>
									<summary>Read the full recommendation</summary>
									<blockquote class="full">
										{#each job.recommendation.paragraphs as paragraph (paragraph)}
											<p>{paragraph}</p>
										{/each}
									</blockquote>
								</details>
							</div>
						{/if}
					</div>
				</li>
			{/each}
		</ol>

		<Publications />
	</div>
</section>

<style>
	.timeline {
		max-width: 840px;
		margin: 0;
		padding: 0;
		list-style: none;
	}

	.timeline li {
		display: grid;
		gap: var(--space-1);
		padding-block: var(--space-5);
		border-bottom: 1px solid var(--color-border);
	}

	.timeline li:first-child {
		padding-top: 0;
	}

	.timeline li:last-child {
		border-bottom: 0;
	}

	@media (min-width: 640px) {
		.timeline li {
			grid-template-columns: 200px 1fr;
			gap: var(--space-5);
		}
	}

	.period {
		font-family: var(--font-mono);
		font-size: 0.875rem;
		color: var(--color-muted);
		padding-top: 0.2em;
	}

	h3 {
		font-size: 1.25rem;
	}

	.recommendation {
		max-width: var(--text-max);
		margin: var(--space-4) 0 0;
		padding-left: var(--space-4);
		border-left: 3px solid var(--color-accent);
	}

	.recommendation figure {
		margin: 0;
	}

	.recommendation blockquote {
		margin: 0;
		line-height: 1.6;
	}

	figure blockquote {
		font-style: italic;
	}

	figcaption {
		margin-top: var(--space-2);
		font-size: 0.875rem;
	}

	details {
		margin-top: var(--space-3);
	}

	summary {
		width: fit-content;
		font-size: 0.875rem;
		font-weight: 600;
		color: var(--color-accent);
		cursor: pointer;
	}

	.full {
		display: grid;
		gap: var(--space-3);
		margin-top: var(--space-3);
	}
</style>
