import 'server-only';

import { demoEnabled } from '@/modules/auth/server/demo-auth';
import { filterPractices } from '../lib/filterPractices';
import { practiceKindLabels } from '../lib/kinds';
import { practices } from '../mock/practices';
import type { PracticeKind } from '../model/types';
import { getPublishedPractice, listPublishedPractices } from './demo-practices';

export const practiceSlugPattern = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;

export const isPracticesDemoEnabled = () =>
  demoEnabled() && process.env.PRACTICES_API_MODE === 'demo';

export async function getDemoPractice(slug: string) {
  return practices.find(practice => practice.slug === slug) ?? await getPublishedPractice(slug);
}

export async function getDemoPracticeList(params: URLSearchParams) {
  const query = (params.get('q') ?? '').trim();
  const kind = params.get('kind');
  if ([...query].length > 100 || (kind !== null && !Object.hasOwn(practiceKindLabels, kind))) {
    return null;
  }
  const published = await listPublishedPractices();
  const tags = params.getAll('tags').map(tag => tag.trim()).filter(Boolean);
  const items = filterPractices([...practices, ...published], query, kind as PracticeKind | null, tags);
  return { items, total: items.length };
}

export async function fetchPublicPractices(slug?: string, searchParams?: URLSearchParams) {
  const base = new URL(process.env.PRACTICES_API_BASE_URL || process.env.AUTH_API_BASE_URL || '');
  if (!['http:', 'https:'].includes(base.protocol) || base.username || base.password ||
      base.pathname !== '/' || base.search || base.hash) {
    throw new Error('Invalid practices API base URL');
  }

  const path = slug === undefined ? '/api/v1/practices' : `/api/v1/practices/${encodeURIComponent(slug)}`;
  const url = new URL(path, base);
  if (searchParams) {
    for (const [key, value] of searchParams) {
      if (key === 'q' || key === 'kind' || key === 'tags') url.searchParams.append(key, value);
    }
  }
  const response = await fetch(url, {
    cache: 'no-store', redirect: 'error', signal: AbortSignal.timeout(8000),
  });
  if (response.headers.get('content-type')?.split(';', 1)[0].trim().toLowerCase() !== 'application/json') {
    throw new Error('Expected JSON from the practices API');
  }
  return response;
}
