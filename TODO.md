# Task Checklist

## ✅ Completed

- [x] Initialize git repository and create branch structure
- [x] Create project structure and Docker setup
- [x] Create database schema and migration scripts
- [x] Create legacy anti-pattern artifacts (views, functions, sprocs)

## 🚧 In Progress

- [ ] **Implement legacy bad code (Dapper god repository)** ← CURRENT
  - Issue: .NET projects created in wrong nested directory
  - Need to fix structure before continuing

## 📋 Pending - Main Branch (Legacy/Bad)

- [ ] Create legacy API endpoints
- [ ] Add legacy smoke tests demonstrating smells
- [ ] Create seed data and helper scripts
- [ ] Write documentation for legacy branch (README, walkthrough)
- [ ] Make scripts executable
- [ ] Test end-to-end setup
- [ ] Commit main branch

## 📋 Pending - Refactor Branch (Clean)

- [ ] Create refactor branch with clean architecture
- [ ] Implement domain layer (entities, value objects, services)
- [ ] Implement application layer (use cases, interfaces)
- [ ] Implement infrastructure layer (Dapper repositories)
- [ ] Create refactored API with clean endpoints
- [ ] Add comprehensive tests for refactored code
- [ ] Write scorecard and interview evaluation guide
- [ ] Commit refactor branch

## Next Immediate Actions

1. **Fix project structure** (see HANDOFF.md for details)
2. **Add NuGet packages** to all projects
3. **Implement BomRepository.cs** with 4 anti-pattern methods
4. **Implement API endpoints** in Bom.Api
5. **Write smoke tests** in Bom.Tests

---
See `HANDOFF.md` for detailed context and instructions.
