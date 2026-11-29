ALTER TABLE practices
    ALTER COLUMN summary TYPE VARCHAR(600),
    ADD COLUMN duration_estimated BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN before_start TEXT NOT NULL DEFAULT '',
    ADD COLUMN important TEXT NOT NULL DEFAULT '';

CREATE TABLE practice_submissions (
    id UUID PRIMARY KEY,
    practice_id BIGINT NOT NULL UNIQUE REFERENCES practices(id),
    author_id BIGINT NOT NULL REFERENCES auth_users(id),
    status VARCHAR(16) NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    reviewed_by BIGINT REFERENCES auth_users(id),
    reviewed_at TIMESTAMPTZ,
    CHECK ((status = 'pending' AND reviewed_by IS NULL AND reviewed_at IS NULL)
        OR (status IN ('approved', 'rejected') AND reviewed_by IS NOT NULL AND reviewed_at IS NOT NULL))
);

CREATE INDEX practice_submissions_pending_idx ON practice_submissions(created_at DESC, id DESC)
    WHERE status = 'pending';

-- Keep earlier backend fixtures in storage, but publish the editorial
-- catalog already used by the frontend.
UPDATE practices p SET status = 'draft'
FROM (VALUES
    ('long-exhale', TIMESTAMPTZ '2026-10-23T10:00:00Z'),
    ('even-breathing', TIMESTAMPTZ '2026-10-22T10:00:00Z'),
    ('five-four-three-two-one', TIMESTAMPTZ '2026-10-21T10:00:00Z'),
    ('feet-support', TIMESTAMPTZ '2026-10-20T10:00:00Z'),
    ('two-minute-pause', TIMESTAMPTZ '2026-10-19T10:00:00Z'),
    ('unload-next-hour', TIMESTAMPTZ '2026-10-18T10:00:00Z'),
    ('three-minutes-attention', TIMESTAMPTZ '2026-10-17T10:00:00Z'),
    ('notice-and-name', TIMESTAMPTZ '2026-10-16T10:00:00Z'),
    ('exam-checklist', TIMESTAMPTZ '2026-10-15T10:00:00Z'),
    ('overload-checklist', TIMESTAMPTZ '2026-10-14T10:00:00Z')
) AS seed(slug, published_at)
WHERE p.slug = seed.slug
  AND p.published_at = seed.published_at
  AND p.created_at = p.updated_at
  AND p.status = 'published';

-- Initial editorial catalog from frontend/src/modules/practices/mock/practices.ts.
INSERT INTO practices (slug, kind, title, summary, duration_minutes, duration_estimated,
                       tags, steps, boundaries, before_start, important, status, published_at)
SELECT value->>'slug', value->>'kind', value->>'title', value->>'summary',
       (value->>'durationMinutes')::integer, COALESCE((value->>'durationEstimated')::boolean, FALSE),
       value->'tags', value->'steps', value->'boundaries',
       COALESCE(value->>'beforeStart', ''), COALESCE(value->>'important', ''),
       'published', TIMESTAMPTZ '2026-11-29T00:00:00Z'
FROM jsonb_array_elements($catalog$
[
  {
    "slug": "grounding-5-4-3-2-1",
    "kind": "grounding",
    "title": "Техника заземления 5–4–3–2–1",
    "summary": "Найдите пять вещей, на которых сможете остановить взгляд.",
    "durationMinutes": 5,
    "durationEstimated": true,
    "tags": [
      "заземление",
      "ощущения"
    ],
    "steps": [
      "Найдите пять вещей, на которых сможете остановить взгляд. Потратьте несколько минут на то, чтобы внимательно рассмотреть пять объектов, расположенных рядом, со всеми их мельчайшими деталями.",
      "Почувствуйте четыре тактильных ощущения. Это может быть ощущение свитера на вашей коже, мягкость подушки или шероховатость стола. Потратьте несколько минут на то, чтобы сосредоточиться и прочувствовать каждое ощущение.",
      "Прислушайтесь к трём различным звукам. Что вы слышите? Пение птиц? Движение транспорта вдалеке? Ветер, раскачивающий деревья? Внимательно прислушайтесь к окружающим звукам, сосредоточьтесь на них.",
      "Сконцентрируйте внимание на двух запахах. С запахами дело может обстоять сложнее, но вокруг вас должно быть что-то, на чем вы сможете сосредоточиться. Вы можете почувствовать запах ваших духов, выпечки или книжных страниц.",
      "Найдите одну вещь, вкус которой вы можете почувствовать. Представьте вкус ваших любимых конфет или напитка. Сосредоточьтесь на том, как это ощущается во рту. Повторяйте упражнение по мере необходимости."
    ],
    "boundaries": []
  },
  {
    "slug": "muscle-relaxation",
    "kind": "mindfulness",
    "title": "Мышечная релаксация",
    "summary": "Сядьте на стул, расслабьтесь и поочередно напрягайте мышцы своего тела, начиная с головы, заканчивая ступнями.",
    "durationMinutes": 4,
    "durationEstimated": true,
    "tags": [
      "релаксация",
      "тело"
    ],
    "steps": [
      "Сильно напрягите мышцы лица, затем расслабьте.",
      "Выпрямите руки, напрягите их и расслабьте.",
      "Напрягите руки и грудную клетку, затем расслабьте.",
      "Вытяните и напрягите ноги, стопы и пальцы, затем расслабьте."
    ],
    "boundaries": [],
    "beforeStart": "Сядьте на стул, расслабьтесь и поочередно напрягайте мышцы своего тела, начиная с головы, заканчивая ступнями.",
    "important": "Концентрируйтесь на ощущениях, которые возникают в теле (тепло, легкость, покалывания).\n\nНапряжение длится 7 секунд, расслабление — 30–40 секунд."
  },
  {
    "slug": "breathing-4-7-8",
    "kind": "breathing",
    "title": "Техника дыхания 4/7/8",
    "summary": "Сосредоточьтесь на своем дыхании: вдох следует делать через нос, выдох — через рот.",
    "durationMinutes": 3,
    "durationEstimated": true,
    "tags": [
      "дыхание",
      "самопомощь"
    ],
    "steps": [
      "Сделайте глубокий вдох, мысленно считая до четырех. Представляйте, как воздух наполняет все тело. Задержите дыхание, считая до семи. Сделайте медленный выдох через рот, отсчитывая восемь секунд. На выдохе «выпускайте» все ваши волнения.",
      "Сделайте небольшую паузу перед следующим вдохом. Повторите упражнение 5–7 раз."
    ],
    "boundaries": [],
    "beforeStart": "Сядьте ровно, руки положите на колени, глаза можно закрыть. Сосредоточьтесь на своем дыхании: вдох следует делать через нос, выдох — через рот.",
    "important": "Также данная дыхательная техника «4/7/8» помогает улучшить качество сна."
  },
  {
    "slug": "safe-place-visualization",
    "kind": "mindfulness",
    "title": "Техника «Место силы»",
    "summary": "Представьте себе спокойное, уютное место — это может быть дом, лес или вымышленное пространство.",
    "durationMinutes": 5,
    "durationEstimated": true,
    "tags": [
      "визуализация",
      "спокойствие"
    ],
    "steps": [
      "Сядьте или лягте в удобное положение, закройте глаза и сосредоточьтесь на своем дыхании. Представьте себе спокойное, уютное место — это может быть дом, лес или вымышленное пространство.",
      "Погрузитесь в него. Вообразите детали окружающей обстановки: звуки, запахи, интерьер, пейзажи. Представьте себя в этом месте. Почувствуйте спокойствие, которое вас наполняет.",
      "Продолжайте находиться в этом уютном месте столько, сколько понадобится. Теперь у вас есть свое место силы! Помните, что вы всегда можете вернуться в него."
    ],
    "boundaries": []
  },
  {
    "slug": "warm-blanket",
    "kind": "mindfulness",
    "title": "Упражнение «Теплое одеяло»",
    "summary": "Представьте, что кто-то очень добрый и заботливый (или вы сами) укрывает вас теплым пушистым одеялом.",
    "durationMinutes": 5,
    "durationEstimated": true,
    "tags": [
      "забота о себе",
      "воображение"
    ],
    "steps": [
      "Представьте, что кто-то очень добрый и заботливый (или вы сами) укрывает вас теплым пушистым одеялом.",
      "Прислушайтесь к ощущениям в теле, к своим чувствам и желаниям. Представьте само теплое одеяло, которое нужно именно сейчас. Это может быть образ одеяла из детства, любимый плед из настоящего или совершенно новый образ.",
      "Укутывание начните со ступней. Представьте, как ваши ноги становятся теплее и тяжелеют под весом одеяла.",
      "Продолжайте укутывать себя, поднимаясь к самой макушке. В процессе можно приобнять себя. Вы можете находиться в этих теплых «объятиях» столько, сколько захочется.",
      "Завершая упражнение, представьте, как вы снимаете одеяло. Прислушайтесь к своим ощущениям, постарайтесь запомнить это умиротворяющее состояние.",
      "Вы можете мысленно выбрать место, где будет храниться одеяло, чтобы вновь его взять, когда оно вам понадобится."
    ],
    "boundaries": []
  },
  {
    "slug": "three-good-events",
    "kind": "mindfulness",
    "title": "Упражнение «Три хороших события»",
    "summary": "В конце дня, перед сном, постарайтесь вспомнить и записать три хорошие вещи, которые произошли с вами за этот день.",
    "durationMinutes": 3,
    "durationEstimated": true,
    "tags": [
      "рефлексия",
      "забота о себе"
    ],
    "steps": [
      "В конце дня, перед сном, постарайтесь вспомнить и записать три хорошие вещи, которые произошли с вами за этот день.",
      "Поразмышляйте, почему эти события были позитивными для вас, кто принимал в них участие, какие эмоции вы испытывали.",
      "Зная, что к концу дня вам нужно будет выписать три хороших события, вы активнее будете замечать моменты, которые вас радуют."
    ],
    "boundaries": []
  }
]
$catalog$::jsonb) WITH ORDINALITY AS item(value, position)
ORDER BY position
ON CONFLICT (slug) DO NOTHING;
