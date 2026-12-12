import { useState } from "react";
import {
  ArrowLeft,
  BookOpen,
  ClipboardList,
  Clock3,
  FileCheck2,
  FolderOpen,
} from "lucide-react";

type Props = {
  onBack: () => void;
};

type Section = "Overview" | "Assignment Library" | "Allocations";

const sections: Section[] = [
  "Overview",
  "Assignment Library",
  "Allocations",
];

export default function AssignmentManagement({ onBack }: Props) {
  const [activeSection, setActiveSection] =
    useState<Section>("Overview");

  const metrics = [
    {
      label: "Published templates",
      icon: <BookOpen size={20} />,
    },
    {
      label: "Active allocations",
      icon: <ClipboardList size={20} />,
    },
    {
      label: "Awaiting review",
      icon: <FileCheck2 size={20} />,
    },
    {
      label: "Overdue allocations",
      icon: <Clock3 size={20} />,
    },
  ];

  return (
    <section className="assignment-management">
      <button type="button" className="text-button" onClick={onBack}>
        <ArrowLeft size={16} />
        Back to Admin Dashboard
      </button>

      <div className="panel learning-panel">
        <div className="eyebrow">GEEKHUB SKILLS LAB · ADMINISTRATION</div>
        <h2>Assignment Management</h2>
        <p>
          Create and manage assignment templates, allocate work to members,
          and oversee submissions and reviews across GeekHub.
        </p>
      </div>

      <div className="assignment-tabs" aria-label="Assignment management sections">
        {sections.map((section) => (
          <button
            key={section}
            type="button"
            className={
              activeSection === section
                ? "primary-button"
                : "secondary-button"
            }
            onClick={() => setActiveSection(section)}
            aria-pressed={activeSection === section}
          >
            {section}
          </button>
        ))}
      </div>

      {activeSection === "Overview" && (
        <>
          <div className="stats-grid">
            {metrics.map((metric) => (
              <div className="stat-card" key={metric.label}>
                <div className="stat-icon">{metric.icon}</div>
                <span>{metric.label}</span>
                <strong>—</strong>
                <small>Live figures will appear when assignment records are connected.</small>
              </div>
            ))}
          </div>

          <div className="panel">
            <div className="eyebrow">MANAGEMENT WORKSPACE</div>
            <h3>Assignment operations</h3>
            <p>
              The assignment workflow will bring together the common
              mandatory foundation, private individual assignments,
              and specialist assessments.
            </p>
            <p>
              Assignment categories include diagnostic and baseline work,
              learning and practice, formal practical assessment, and
              productive client work.
            </p>
          </div>
        </>
      )}

      {activeSection === "Assignment Library" && (
        <div className="panel">
          <div className="eyebrow">ASSIGNMENT DEFINITIONS</div>
          <h3>Assignment Library</h3>
          <p>
            Manage reusable assignment templates, their versions,
            instructions, deliverables, categories and applicable departments.
          </p>

          <div className="assignment-empty-state">
            <FolderOpen size={32} />
            <h3>No assignment templates connected yet</h3>
            <p>
              Published, draft and archived templates will appear here
              once the assignment records are connected.
            </p>
          </div>
        </div>
      )}

      {activeSection === "Allocations" && (
        <div className="panel">
          <div className="eyebrow">MEMBER ASSIGNMENTS</div>
          <h3>Allocations</h3>
          <p>
            Allocate assignments department-wide, to selected groups or
            cohorts, or to individual members. Each allocation will retain
            its own instructions, deadline and assignment version.
          </p>

          <div className="assignment-empty-state">
            <ClipboardList size={32} />
            <h3>No assignment allocations connected yet</h3>
            <p>
              Member allocations and their progress will appear here
              once the assignment records are connected.
            </p>
          </div>
        </div>
      )}
    </section>
  );
}
