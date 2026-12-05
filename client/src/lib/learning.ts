import { supabase } from "./supabase";

export type LearningPathway = {
  id: string;
  title: string;
  slug: string;
  description: string | null;
  pathway_type: "SHARED" | "DEPARTMENTAL" | "SPECIALITY";
  status: "DRAFT" | "PUBLISHED" | "ARCHIVED";
  published_at: string | null;
};

export type LearningModule = {
  id: string;
  pathway_id: string;
  title: string;
  summary: string | null;
  position: number;
};

export type LearningLesson = {
  id: string;
  module_id: string;
  title: string;
  summary: string | null;
  content_markdown: string | null;
  learning_objectives: string[];
  duration_minutes: number | null;
  position: number;
  is_required: boolean;
};

export type LearningEnrolment = {
  id: string;
  pathway_id: string;
  learner_id: string;
  enrolment_method: "SELF" | "ASSIGNED";
  status: "ACTIVE" | "COMPLETED" | "WITHDRAWN";
  enrolled_at: string;
  completed_at: string | null;
};

export type LessonProgress = {
  id: string;
  learner_id: string;
  lesson_id: string;
  status: "IN_PROGRESS" | "COMPLETED";
  started_at: string;
  completed_at: string | null;
  last_accessed_at: string;
};

export type LearningOverview = {
  pathways: LearningPathway[];
  modules: LearningModule[];
  lessons: LearningLesson[];
  enrolments: LearningEnrolment[];
  progress: LessonProgress[];
};

export async function fetchLearningOverview(
  learnerId: string,
): Promise<LearningOverview> {
  const { data: pathways, error: pathwaysError } = await supabase
    .from("learning_pathways")
    .select(
      "id, title, slug, description, pathway_type, status, published_at",
    )
    .eq("status", "PUBLISHED")
    .order("title");

  if (pathwaysError) {
    throw new Error(`Could not load learning pathways: ${pathwaysError.message}`);
  }

  const pathwayIds = (pathways ?? []).map((pathway) => pathway.id);

  const [
    { data: enrolments, error: enrolmentsError },
    { data: progress, error: progressError },
  ] = await Promise.all([
    supabase
      .from("pathway_enrolments")
      .select(
        "id, pathway_id, learner_id, enrolment_method, status, enrolled_at, completed_at",
      )
      .eq("learner_id", learnerId)
      .order("enrolled_at", { ascending: false }),

    supabase
      .from("learner_lesson_progress")
      .select(
        "id, learner_id, lesson_id, status, started_at, completed_at, last_accessed_at",
      )
      .eq("learner_id", learnerId),
  ]);

  if (enrolmentsError) {
    throw new Error(`Could not load your enrolments: ${enrolmentsError.message}`);
  }

  if (progressError) {
    throw new Error(`Could not load your lesson progress: ${progressError.message}`);
  }

  if (pathwayIds.length === 0) {
    return {
      pathways: (pathways ?? []) as LearningPathway[],
      modules: [],
      lessons: [],
      enrolments: (enrolments ?? []) as LearningEnrolment[],
      progress: (progress ?? []) as LessonProgress[],
    };
  }

  const { data: modules, error: modulesError } = await supabase
    .from("learning_modules")
    .select("id, pathway_id, title, summary, position")
    .in("pathway_id", pathwayIds)
    .order("position");

  if (modulesError) {
    throw new Error(`Could not load learning modules: ${modulesError.message}`);
  }

  const moduleIds = (modules ?? []).map((module) => module.id);

  let lessons: LearningLesson[] = [];

  if (moduleIds.length > 0) {
    const { data: lessonRows, error: lessonsError } = await supabase
      .from("learning_lessons")
      .select(
        "id, module_id, title, summary, content_markdown, learning_objectives, duration_minutes, position, is_required",
      )
      .in("module_id", moduleIds)
      .order("position");

    if (lessonsError) {
      throw new Error(`Could not load lessons: ${lessonsError.message}`);
    }

    lessons = (lessonRows ?? []) as LearningLesson[];
  }

  return {
    pathways: (pathways ?? []) as LearningPathway[],
    modules: (modules ?? []) as LearningModule[],
    lessons,
    enrolments: (enrolments ?? []) as LearningEnrolment[],
    progress: (progress ?? []) as LessonProgress[],
  };
}

export type LearningAdministrationOverview = {
  pathways: LearningPathway[];
  pathwayDepartments: {
    id: string;
    pathway_id: string;
    department_id: string;
  }[];
  departments: {
    id: string;
    name: string;
    is_active: boolean;
  }[];
  modules: LearningModule[];
  lessons: LearningLesson[];
  enrolments: LearningEnrolment[];
  progress: LessonProgress[];
  competencies: {
    id: string;
    name: string;
    description: string | null;
    evidence_guidance: string | null;
  }[];
  moduleCompetencies: {
    module_id: string;
    competency_id: string;
  }[];
  achievements: {
    id: string;
    learner_id: string;
    competency_id: string;
    module_id: string | null;
    review_status: string;
    evidence_description: string | null;
    reviewed_by: string | null;
    reviewer_notes: string | null;
    reviewed_at: string | null;
    created_at: string;
  }[];
  profiles: {
    id: string;
    display_name: string;
    status: string;
  }[];
};

export async function fetchLearningAdministrationOverview(): Promise<LearningAdministrationOverview> {
  const { data: pathwayRows, error: pathwaysError } = await supabase
    .from("learning_pathways")
    .select(
      "id, title, slug, description, pathway_type, status, published_at",
    )
    .order("title");

  if (pathwaysError) {
    throw new Error(
      `Could not load administration pathways: ${pathwaysError.message}`,
    );
  }

  const pathways = (pathwayRows ?? []) as LearningPathway[];
  const pathwayIds = pathways.map((pathway) => pathway.id);

  const emptyResult: LearningAdministrationOverview = {
    pathways,
    pathwayDepartments: [],
    departments: [],
    modules: [],
    lessons: [],
    enrolments: [],
    progress: [],
    competencies: [],
    moduleCompetencies: [],
    achievements: [],
    profiles: [],
  };

  if (pathwayIds.length === 0) return emptyResult;

  const [
    { data: pathwayDepartmentRows, error: pathwayDepartmentsError },
    { data: moduleRows, error: modulesError },
    { data: enrolmentRows, error: enrolmentsError },
  ] = await Promise.all([
    supabase
      .from("pathway_departments")
      .select("id, pathway_id, department_id")
      .in("pathway_id", pathwayIds),

    supabase
      .from("learning_modules")
      .select("id, pathway_id, title, summary, position")
      .in("pathway_id", pathwayIds)
      .order("position"),

    supabase
      .from("pathway_enrolments")
      .select(
        "id, pathway_id, learner_id, enrolment_method, status, enrolled_at, completed_at",
      )
      .in("pathway_id", pathwayIds)
      .order("enrolled_at", { ascending: false }),
  ]);

  if (pathwayDepartmentsError) {
    throw new Error(
      `Could not load pathway ownership: ${pathwayDepartmentsError.message}`,
    );
  }
  if (modulesError) {
    throw new Error(`Could not load administration modules: ${modulesError.message}`);
  }
  if (enrolmentsError) {
    throw new Error(`Could not load pathway enrolments: ${enrolmentsError.message}`);
  }

  const pathwayDepartments = pathwayDepartmentRows ?? [];
  const modules = (moduleRows ?? []) as LearningModule[];
  const enrolments = (enrolmentRows ?? []) as LearningEnrolment[];
  const moduleIds = modules.map((module) => module.id);
  const departmentIds = [...new Set(
    pathwayDepartments.map((item) => item.department_id),
  )];

  const [
    { data: departmentRows, error: departmentsError },
    { data: lessonRows, error: lessonsError },
    { data: moduleCompetencyRows, error: moduleCompetenciesError },
  ] = await Promise.all([
    departmentIds.length
      ? supabase
          .from("departments")
          .select("id, name, is_active")
          .in("id", departmentIds)
      : Promise.resolve({ data: [], error: null }),

    moduleIds.length
      ? supabase
          .from("learning_lessons")
          .select(
            "id, module_id, title, summary, content_markdown, learning_objectives, duration_minutes, position, is_required",
          )
          .in("module_id", moduleIds)
          .order("position")
      : Promise.resolve({ data: [], error: null }),

    moduleIds.length
      ? supabase
          .from("module_competencies")
          .select("module_id, competency_id")
          .in("module_id", moduleIds)
      : Promise.resolve({ data: [], error: null }),
  ]);

  if (departmentsError) {
    throw new Error(`Could not load departments: ${departmentsError.message}`);
  }
  if (lessonsError) {
    throw new Error(`Could not load administration lessons: ${lessonsError.message}`);
  }
  if (moduleCompetenciesError) {
    throw new Error(
      `Could not load module competency mappings: ${moduleCompetenciesError.message}`,
    );
  }

  const departments = departmentRows ?? [];
  const lessons = (lessonRows ?? []) as LearningLesson[];
  const moduleCompetencies = moduleCompetencyRows ?? [];
  const lessonIds = lessons.map((lesson) => lesson.id);
  const competencyIds = [...new Set(
    moduleCompetencies.map((item) => item.competency_id),
  )];

  const [
    { data: progressRows, error: progressError },
    { data: competencyRows, error: competenciesError },
  ] = await Promise.all([
    lessonIds.length
      ? supabase
          .from("learner_lesson_progress")
          .select(
            "id, learner_id, lesson_id, status, started_at, completed_at, last_accessed_at",
          )
          .in("lesson_id", lessonIds)
      : Promise.resolve({ data: [], error: null }),

    competencyIds.length
      ? supabase
          .from("competencies")
          .select("id, name, description, evidence_guidance")
          .in("id", competencyIds)
      : Promise.resolve({ data: [], error: null }),
  ]);

  if (progressError) {
    throw new Error(`Could not load learner lesson activity: ${progressError.message}`);
  }
  if (competenciesError) {
    throw new Error(`Could not load competencies: ${competenciesError.message}`);
  }

  const progress = (progressRows ?? []) as LessonProgress[];
  const competencies = competencyRows ?? [];

  const { data: achievementRows, error: achievementsError } =
    competencyIds.length
      ? await supabase
          .from("competency_achievements")
          .select(
            "id, learner_id, competency_id, module_id, review_status, evidence_description, reviewed_by, reviewer_notes, reviewed_at, created_at",
          )
          .in("competency_id", competencyIds)
      : { data: [], error: null };

  if (achievementsError) {
    throw new Error(
      `Could not load competency achievements: ${achievementsError.message}`,
    );
  }

  const achievements = achievementRows ?? [];
  const profileIds = [...new Set([
    ...enrolments.map((item) => item.learner_id),
    ...progress.map((item) => item.learner_id),
    ...achievements.flatMap((item) =>
      [item.learner_id, item.reviewed_by].filter(
        (id): id is string => Boolean(id),
      ),
    ),
  ])];

  const { data: profileRows, error: profilesError } = profileIds.length
    ? await supabase
        .from("profiles")
        .select("id, display_name, status")
        .in("id", profileIds)
    : { data: [], error: null };

  if (profilesError) {
    throw new Error(`Could not load learner profiles: ${profilesError.message}`);
  }

  return {
    ...emptyResult,
    pathwayDepartments,
    departments,
    modules,
    lessons,
    enrolments,
    progress,
    competencies,
    moduleCompetencies,
    achievements,
    profiles: profileRows ?? [],
  };
}


export async function startLearningLesson(lessonId: string): Promise<string> {
  const { data, error } = await supabase.rpc("learning_start_lesson", {
    p_lesson_id: lessonId,
  });

  if (error) {
    throw new Error(`Could not start lesson: ${error.message}`);
  }

  if (!data) {
    throw new Error("The lesson could not be started.");
  }

  return data;
}

export async function completeLearningLesson(
  lessonId: string,
): Promise<string> {
  const { data, error } = await supabase.rpc("learning_complete_lesson", {
    p_lesson_id: lessonId,
  });

  if (error) {
    throw new Error(`Could not complete lesson: ${error.message}`);
  }

  if (!data) {
    throw new Error("The lesson could not be completed.");
  }

  return data;
}
