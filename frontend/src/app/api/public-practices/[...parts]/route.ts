import { NextRequest, NextResponse } from 'next/server';
import {
  fetchPublicPractices, getDemoPractice, getDemoPracticeList, isPracticesDemoEnabled, practiceSlugPattern,
} from '@/modules/practices/server/public-practices';

export const dynamic = 'force-dynamic';
const headers = { 'Cache-Control': 'no-store' };

export async function GET(req: NextRequest, { params }: { params: Promise<{ parts: string[] }> }) {
  const { parts } = await params;
  const slug = parts[1];
  if (parts[0] !== 'practices' || parts.length > 2 || (slug !== undefined && !practiceSlugPattern.test(slug))) {
    return NextResponse.json({ message: 'Не найдено' }, { status: 404, headers });
  }

  try {
    if (isPracticesDemoEnabled()) {
      if (slug !== undefined) {
        const practice = await getDemoPractice(slug);
        return practice
          ? NextResponse.json(practice, { headers })
          : NextResponse.json({ message: 'Не найдено' }, { status: 404, headers });
      }
      const list = await getDemoPracticeList(req.nextUrl.searchParams);
      return list
        ? NextResponse.json(list, { headers })
        : NextResponse.json({ code: 'invalid_query', message: 'Проверьте параметры поиска' }, { status: 400, headers });
    }
    const response = await fetchPublicPractices(slug, req.nextUrl.searchParams);
    const responseHeaders = new Headers({ ...headers, 'Content-Type': 'application/json; charset=utf-8' });
    const requestId = response.headers.get('x-request-id');
    if (requestId) responseHeaders.set('X-Request-ID', requestId);
    return new Response(response.body, { status: response.status, headers: responseHeaders });
  } catch {
    return NextResponse.json({ message: 'Сервис практик временно недоступен' }, { status: 503, headers });
  }
}
