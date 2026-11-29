import { PublicShell } from '@/modules/navigation/components/PublicShell';
import { notFound } from 'next/navigation';
import { PracticeView } from '@/modules/practices/components/PracticeView';
import {
  fetchPublicPractices, getDemoPractice, isPracticesDemoEnabled, practiceSlugPattern,
} from '@/modules/practices/server/public-practices';
import type { Practice } from '@/modules/practices/model/types';
import '../practices.css';

export const dynamic = 'force-dynamic';

async function loadPractice(slug: string): Promise<Practice | null> {
  if (isPracticesDemoEnabled()) return getDemoPractice(slug);
  const response = await fetchPublicPractices(slug);
  if (response.status === 404) return null;
  if (!response.ok) throw new Error('The practices API could not load the practice');
  return response.json();
}

export default async function PracticePage({ params }: { params: Promise<{ slug: string }> }) {
  const { slug } = await params;
  if (!practiceSlugPattern.test(slug)) notFound();

  let practice: Practice | null;
  try {
    practice = await loadPractice(slug);
  } catch {
    return (
      <PublicShell activeHref="/practices" mainClassName="route-practices">
        <div className="catalogState catalogStateError" role="alert">
          <span className="catalogStateIcon" aria-hidden="true">!</span>
          <h2>Практика временно недоступна</h2>
          <p>Сервис практик не отвечает. Попробуйте открыть страницу позже.</p>
        </div>
      </PublicShell>
    );
  }
  if (!practice) notFound();

  return (
    <PublicShell activeHref="/practices" mainClassName="route-practices">
      <PracticeView practice={practice} />
    </PublicShell>
  );
}
