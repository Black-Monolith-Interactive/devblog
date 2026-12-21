export const SITE_TITLE = 'Black Monolith Interactive — Dev Log';
export const SITE_SHORT = 'BLACK MONOLITH';
export const SITE_DESCRIPTION =
	'Dispatches from a small studio making real games for dead hardware. What we built, what broke, and what we learnt.';
export const GITHUB_ORG = 'https://github.com/Black-Monolith-Interactive';

/** Prefix a site-relative path with the configured base (GitHub Pages project path). */
export function url(path: string): string {
	const base = import.meta.env.BASE_URL.replace(/\/$/, '');
	return `${base}/${path.replace(/^\//, '')}`;
}
