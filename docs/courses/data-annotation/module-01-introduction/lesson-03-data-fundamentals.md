# Module 01 · Lesson 03: Data Fundamentals — Types, Formats, Records, Fields and Metadata

**Course:** Professional Data Annotation & AI Data Operations  
**Module:** Introduction to Data Annotation  
**Lesson:** 03  
**Estimated study time:** 60–75 minutes  
**Prerequisites:** Lessons 01 and 02

## 1. Learning objectives

By the end of this lesson, you should be able to:

1. Explain what data is and identify common data types.
2. Distinguish structured, semi-structured and unstructured data.
3. Explain datasets, records, fields, values and metadata.
4. Recognise common formats such as CSV, JSON, TXT and XML.
5. Inspect a small dataset and identify missing or inconsistent information.
6. Explain why data preparation matters before annotation.

## 2. What exactly is data?

**Data** is information collected, stored or generated so that it can be interpreted, processed, analysed or used by people and computer systems.

Examples include a customer's name and order number, a photograph of a vehicle, a recording of someone speaking, a spreadsheet of sales figures, a video showing people entering a building, or a chatbot conversation.

In data annotation, we work with different forms of information and add structure or meaning according to a defined task.

### Three broad categories of data

**Structured data** is organised into a predefined format, usually rows and columns. Examples include customer databases, payroll records, inventory tables and sales spreadsheets.

**Semi-structured data** has some organisation through tags, keys or markers, but does not necessarily follow a fixed table structure. Examples include JSON, XML, emails with headers and many application logs.

**Unstructured data** does not follow a predefined tabular structure. Examples include free-form text, photographs, audio recordings and videos.

These categories describe how information is organised, not whether it is useful or accurate. Unstructured data can still contain valuable information.

## 3. Datasets, records, fields and values

Consider this fictional GeekHub customer dataset:

| customer_id | name | location | service |
|---|---|---|---|
| GH001 | Amina | Kitale | Web design |
| GH002 | Brian | Eldoret | SEO |
| GH003 | Carol | Nairobi | Data research |

Important concepts:

- **Dataset:** the entire collection of related information.
- **Record:** one complete entry, usually represented by a row.
- **Field:** a particular attribute or column, such as `location`.
- **Value:** the information stored in a field, such as `Kitale`.
- **Identifier:** a value used to distinguish one record from another, such as `GH001`.

Annotation can happen at different levels:

- Document-level annotation: label an entire document.
- Record-level annotation: label a complete database entry.
- Field-level annotation: label a particular value.
- Span-level annotation: identify a specific word or phrase inside text.
- Pixel-level annotation: label individual pixels in an image.

Knowing the annotation level helps prevent mistakes.

## 4. Common data formats

A format determines how information is represented and which tools can read it.

### CSV — Comma-Separated Values

Commonly used for spreadsheets and tabular datasets.

```csv
customer_id,name,location
GH001,Amina,Kitale
GH002,Brian,Eldoret
GH003,Carol,Nairobi
```

Each line represents a record, and commas separate fields.

### JSON — JavaScript Object Notation

Commonly used by APIs, applications and machine-learning workflows.

```json
{
  "customer_id": "GH001",
  "name": "Amina",
  "location": "Kitale"
}
```

JSON uses keys and values. It can also contain nested objects and arrays.

### TXT — Plain text

Stores text without complex document formatting.

```text
GH001: My order has not arrived.
GH002: Thank you for your excellent service.
```

Common in transcription, text classification and language-processing tasks.

### XML — Extensible Markup Language

Uses tags to describe information.

```xml
<customer>
  <id>GH001</id>
  <name>Amina</name>
  <location>Kitale</location>
</customer>
```

XML appears in document exchange, enterprise systems and structured data feeds.

### Image, audio and video formats

- Images: JPG, JPEG, PNG, WebP.
- Audio: WAV, MP3, FLAC.
- Video: MP4, MOV, AVI.

These formats store media rather than ordinary tabular records. Annotation may require tools that support image regions, audio timestamps, video frames or other modality-specific features.

**Professional distinction:** A file extension is a clue to a file's format, but it is not proof that the contents are valid. Inspect the file and confirm that it can be read correctly.

## 5. What is metadata?

Metadata is **information about data**.

Suppose a photograph is used in an image annotation project. The photograph itself is the data. Its metadata might include:

| Metadata field | Example |
|---|---|
| file_name | vehicle_001.jpg |
| file_type | JPEG |
| image_width | 1920 |
| image_height | 1080 |
| date_collected | 2026-10-15 |
| source | Licensed training dataset |
| annotation_status | Pending |

Metadata helps us understand, organise, track and manage data.

In annotation projects, metadata may also record the annotator ID, annotation date, schema version, review status, dataset version and source or licence information.

Metadata should not be confused with the annotation label itself. For example, `COMPLAINT` may be an annotation label, while `annotator_id` is metadata about who made the annotation.

## 6. Common data problems before annotation

Before annotating a dataset, inspect it for issues that could affect the results.

| Problem | Example | Possible action |
|---|---|---|
| Missing values | Customer has no location | Flag or handle using project rules |
| Duplicates | Same message appears twice | Identify and document |
| Inconsistent formats | `15/10/2026` and `2026-10-15` | Standardise if authorised |
| Invalid values | Age recorded as `-5` | Flag for review |
| Corrupted files | Image cannot open | Isolate and report |
| Encoding problems | Text displays as strange symbols | Inspect encoding and preserve original |
| Ambiguous content | Message has two possible intents | Apply guidelines and flag uncertainty |

Do not automatically remove or correct every problem. Some issues require client approval, and some may be meaningful to the project.

For example, a missing age might be acceptable if age is not relevant to the annotation task. But a missing image in an image-classification task may make the record unusable.

## 7. Worked example: inspect a small dataset

Consider this fictional dataset:

| ID | Message | Date |
|---|---|---|
| GH501 | My delivery is late. | 2026-10-15 |
| GH502 | Thank you for the support. | 2026-10-16 |
| GH503 | My delivery is late. | 2026-10-15 |
| GH504 | Please call me. | Missing |
| GH505 | Can I pay by M-Pesa? | 15/10/2026 |

Observations:

1. GH501 and GH503 appear to contain duplicate messages.
2. GH504 has a missing date.
3. GH501 uses an ISO-style date, while GH505 uses a different date format.
4. All five records have IDs, but the duplicate question still needs investigation.
5. The dataset does not yet have an annotation field.

A preparation log could record these observations without changing the original data.

| ID | Issue | Action |
|---|---|---|
| GH501 | None obvious | Retain |
| GH502 | None obvious | Retain |
| GH503 | Possible duplicate | Flag for review |
| GH504 | Missing date | Flag for review |
| GH505 | Inconsistent date format | Flag for standardisation |

Preparation makes problems visible before they contaminate the annotation process.

## 8. Practical lab — Your first dataset inspection

You are given the following fictional GeekHub dataset:

| ID | Customer | Service | Location | Registration date |
|---|---|---|---|---|
| GH601 | Mary | Web design | Kitale | 2026-10-01 |
| GH602 | Peter | SEO | Eldoret | 2026-10-03 |
| GH603 | Jane | Data research | Nairobi | 2026-10-04 |
| GH604 | David | SEO | Eldoret | 2026-10-03 |
| GH605 | Mary | Web design | Kitale | 2026-10-01 |
| GH606 | Ann | Social media | Missing | 01/10/2026 |

### Part A — Identify the structure

1. How many records are in this dataset?
2. How many fields does it have, excluding the ID?
3. What is the identifier field?
4. What is the value of the `Service` field for GH603?
5. Is this structured, semi-structured or unstructured data?

### Part B — Inspect the quality

Identify:

1. Any possible duplicate records.
2. Any missing values.
3. Any inconsistent date formats.
4. Which records you would flag for review.
5. What additional metadata you would want before beginning annotation.

### Part C — Prepare an annotation-ready structure

Suppose GeekHub wants to classify the services requested by customers.

Suggest three additional fields that could be added to the dataset to support annotation. Explain what each field would contain.

For example, one field could be `service_category`, which stores the approved category assigned by the annotator.

## 9. Knowledge check

1. What is the difference between structured and unstructured data?
2. What is the difference between a record and a field?
3. Give two examples of semi-structured data.
4. What does CSV stand for?
5. Why is JSON common in application development?
6. What is metadata?
7. Why should the original source data be preserved?
8. Should an annotator automatically delete duplicate records? Explain.

## 10. Professional practice checklist

Before starting an annotation task, ask yourself:

- [ ] Do I understand the dataset's purpose?
- [ ] Do I know the source of the data?
- [ ] Can I open and read the files?
- [ ] Are the records identifiable?
- [ ] Are fields and values understandable?
- [ ] Have I checked missing and duplicate records?
- [ ] Are formats consistent enough for the task?
- [ ] Do I understand which metadata must be retained?
- [ ] Have I preserved the original data?
- [ ] Do I have permission to process the data?

## 11. Lesson completion criteria

You complete this lesson when you can:

- Distinguish structured, semi-structured and unstructured data.
- Explain datasets, records, fields, values and metadata.
- Recognise CSV, JSON, TXT and XML.
- Identify at least three data-quality issues.
- Design a basic annotation-ready dataset structure.

**Next lesson:** Module 01 · Lesson 04 — Data Preparation in Practice: Cleaning, Validation, Deduplication and Dataset Splitting.
