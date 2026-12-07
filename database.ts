export type Teacher = {
  id: string;
  full_name: string;
  phone: string | null;
  created_at: string;
};

export type Group = {
  id: string;
  teacher_id: string;
  name: string;
  age_group: string | null;
  school_year: string;
  created_at: string;
};

export type Child = {
  id: string;
  group_id: string;
  teacher_id: string;
  full_name: string;
  gender: "эр" | "эм" | null;
  birth_date: string;
  register_number: string | null;
  home_address: string | null;
  photo_url: string | null;
  father_name: string | null;
  father_phone: string | null;
  father_workplace: string | null;
  mother_name: string | null;
  mother_phone: string | null;
  mother_workplace: string | null;
  guardian_name: string | null;
  guardian_phone: string | null;
  guardian_relation: string | null;
  notes: string | null;
  is_active: boolean;
  created_at: string;
  updated_at: string;
};

export type LearningArea = {
  id: number;
  name: string;
  name_short: string;
};

export type Observation = {
  id: string;
  child_id: string;
  teacher_id: string;
  learning_area_id: number;
  observed_date: string;
  description: string;
  score: 1 | 2 | 3 | 4 | null;
  conclusion: string | null;
  created_at: string;
  updated_at: string;
};

export type ObservationPhoto = {
  id: string;
  observation_id: string;
  photo_url: string;
  created_at: string;
};

export type ObservationWithRelations = Observation & {
  learning_areas: LearningArea;
  observation_photos: ObservationPhoto[];
  children: Pick<Child, "id" | "full_name" | "photo_url">;
};

export const LEARNING_AREAS: LearningArea[] = [
  { id: 1, name: "Эх хэл, харилцаа", name_short: "Эх хэл" },
  { id: 2, name: "Математик", name_short: "Математик" },
  { id: 3, name: "Шинжлэх ухаан, цахим технологи", name_short: "Шинжлэх ухаан" },
  { id: 4, name: "Бие бялдар", name_short: "Бие бялдар" },
  { id: 5, name: "Нийгэмшил, сэтгэл хөдлөл", name_short: "Нийгэмшил" },
  { id: 6, name: "Урлаг, бүтээлч байдал", name_short: "Урлаг" },
  { id: 7, name: "Хөдөлмөр, аюулгүй байдал", name_short: "Хөдөлмөр" },
];

export const SCORE_LABELS: Record<number, string> = {
  1: "Эхлэл түвшин",
  2: "Хөгжиж буй түвшин",
  3: "Тогтвортой түвшин",
  4: "Гүнзгийрсэн түвшин",
};
