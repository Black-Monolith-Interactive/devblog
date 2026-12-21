export const SITE_TITLE = 'Black Monolith Interactive — Dev Log';
export const SITE_SHORT = 'BLACK MONOLITH';
export const SITE_DESCRIPTION =
	'Dispatches from a small studio making real games for dead hardware. What we built, what broke, and what we learnt.';
export const GITHUB_ORG = 'https://github.com/Black-Monolith-Interactive';
export const PLAYTEST_URL = 'https://black-monolith-interactive.github.io/mandy-playtest/';

export interface SocialLink {
	id: 'bluesky' | 'x' | 'youtube' | 'instagram' | 'github';
	name: string;
	handle: string;
	href: string;
}

export const SOCIALS: SocialLink[] = [
	{
		id: 'bluesky',
		name: 'Bluesky',
		handle: '@blkmonolith.bsky.social',
		href: 'https://bsky.app/profile/blkmonolith.bsky.social',
	},
	{
		id: 'x',
		name: 'X',
		handle: '@blackmonolith_',
		href: 'https://x.com/blackmonolith_',
	},
	{
		id: 'youtube',
		name: 'YouTube',
		handle: '@BlackMonolithInteractive',
		href: 'https://www.youtube.com/@BlackMonolithInteractive',
	},
	{
		id: 'instagram',
		name: 'Instagram',
		handle: '@blackmonolithinteractive',
		href: 'https://www.instagram.com/blackmonolithinteractive/',
	},
	{
		id: 'github',
		name: 'GitHub',
		handle: 'Black-Monolith-Interactive',
		href: GITHUB_ORG,
	},
];

/** Prefix a site-relative path with the configured base (GitHub Pages project path). */
export function url(path: string): string {
	const base = import.meta.env.BASE_URL.replace(/\/$/, '');
	return `${base}/${path.replace(/^\//, '')}`;
}
