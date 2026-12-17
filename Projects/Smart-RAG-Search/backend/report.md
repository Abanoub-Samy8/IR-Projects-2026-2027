# IR-RAG Project Report

CS418 — Information Retrieval and Web Search · Practical Exam (10 %)

**Team:** Asser Mohammed (lead, integration, evaluation) · Sara Ahmed (crawling) ·
Hazem Shreif + Mohammed Ashraf (one shared preprocessing task: conversion, dedup,
`preprocess()`) · Bassant Yousry (indexing + retrieval) · Steven Mounir (docs, demo,
social media).

## 1. Introduction

## 2. Objectives

## 3. Corpus Acquisition by Crawling

## 4. Conversion & Noise Removal

## 5. Duplicate Detection

## 6. Text Preprocessing

## 7. Indexing

## 8. Retrieval

## 9. RAG Pipeline

Python backend: retrieve → grounded prompt → local LLM (llama-cpp-python, GGUF) → `{answer, sources}`.
Flutter mobile frontend: question screen, answer + source chips, refusal card.
See `docs/frontend_integration.md` for the agreed JSON contract. State the local model
name/file used (recommended: Qwen2.5 1.5B Instruct Q4_K_M GGUF) and confirm no external API key was used.

## 10. Results & Evaluation

No formal metrics requirement was understood from the doctor, but include the ones we
can measure anyway: `hit@5` / `precision@5`, groundedness, citations and refusal.
The demo must visibly cover every course topic: crawling, conversion, dedup,
preprocessing, indexing, retrieval and RAG answering.

## 11. Challenges & Solutions

## 12. Conclusion & References
