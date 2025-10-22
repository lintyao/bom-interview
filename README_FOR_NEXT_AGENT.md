# 🚀 Start Here - Next Agent Guide

Welcome! You're picking up a partially completed BOM interview repository.

## 📖 Read These Files In Order

1. **`QUICK_START.md`** ⚡ (2 min read)
   - Immediate next steps
   - Commands to fix directory structure
   - What to implement first

2. **`STATUS.md`** 📊 (3 min read)
   - What's done, what's not
   - Current blocker explained
   - Files created vs. files needed

3. **`HANDOFF.md`** 📚 (15 min read)
   - Complete project context
   - Domain model & business rules
   - Full requirements & implementation specs
   - Interview flow & evaluation criteria

4. **`CODE_TEMPLATES.md`** 💻 (5 min read)
   - Ready-to-use anti-pattern code
   - Just copy-paste after fixing directory structure

5. **`TODO.md`** ✅ (2 min read)
   - Simple task checklist

## 🎯 Your Mission

Create a complete, runnable interview repository with:
- **Main branch**: Legacy code with intentional anti-patterns
- **Refactor branch**: Clean architecture implementation

## ⚡ Quick Start (30 seconds)

```bash
# You should be in: /Users/dustinul6/wdmis-projects/bom-interview

# 1. Check current state
pwd  # Should be: /Users/dustinul6/wdmis-projects/bom-interview
git status
git branch  # Should show: * main

# 2. Open these files in your editor
code QUICK_START.md  # or vim, nano, etc.
code HANDOFF.md
code CODE_TEMPLATES.md

# 3. Follow instructions in QUICK_START.md
```

## 📂 Repository Structure (Current)

```
bom-interview/
├── 📘 README_FOR_NEXT_AGENT.md  ← You are here
├── 📘 QUICK_START.md             ← Read this FIRST
├── 📘 HANDOFF.md                 ← Full context
├── 📘 CODE_TEMPLATES.md          ← Copy-paste templates
├── 📘 STATUS.md                  ← Current state
├── 📘 TODO.md                    ← Task list
├── .gitignore                    ✅ Done
├── docker-compose.yml            ✅ Done
├── db/
│   ├── init/
│   │   ├── 001_schema.sql        ✅ Complete DB schema
│   │   ├── 002_legacy_artifacts. ✅ Anti-pattern SQL
│   │   └── 003_seed.sql          ✅ Sample data
│   └── teardown/
│       └── drop_all.sql          ✅ Cleanup script
├── scripts/
│   ├── wait-for-sql.sh           ✅ Created (needs chmod +x)
│   ├── migrate.sh                ✅ Created (needs chmod +x)
│   ├── seed.sh                   ✅ Created (needs chmod +x)
│   ├── reset-db.sh               ✅ Created (needs chmod +x)
│   └── run-all.sh                ✅ Created (needs chmod +x)
└── src/                          ⚠️ NEEDS FIXING (directory nesting issue)
    └── (to be created properly)
```

## 🚧 Current Blocker

The `src/` directory has a nesting issue from incorrect `dotnet new` usage.

**Fix**: Delete and recreate (instructions in `QUICK_START.md`)

## 🎓 What You're Building

An interview repository where:
- Candidate sees BAD code (main branch)
- Candidate refactors to GOOD code
- Candidate cannot peek at refactor branch
- Demonstrates DDD, Clean Architecture, testing skills

## 💡 Key Concepts

- **Main branch** = Legacy/Bad (god repository, SQL logic, DTOs only)
- **Refactor branch** = Clean (Domain/App/Infra layers, rich models)
- **All smells are INTENTIONAL** (this is educational!)

## 📞 Need Context?

| Question | Read This |
|----------|-----------|
| "What am I building?" | `HANDOFF.md` - Project Overview |
| "What's done?" | `STATUS.md` |
| "What do I do right now?" | `QUICK_START.md` |
| "What code do I write?" | `CODE_TEMPLATES.md` |
| "What are the business rules?" | `HANDOFF.md` - Domain Model section |
| "How does the database work?" | Look at `db/init/*.sql` files |

## ⏱️ Time Estimate

- **Fix directory structure**: 5 min
- **Implement legacy code**: 45-60 min
- **Test & documentation**: 30-45 min
- **Refactor branch**: 60-90 min
- **Total**: 2.5-3 hours for experienced .NET dev

## 🎯 Success Criteria

- [ ] Docker starts SQL Server
- [ ] Scripts run migrations & seed data
- [ ] API starts and responds to requests
- [ ] Tests run and demonstrate smells
- [ ] Main branch complete & committed
- [ ] Refactor branch complete & committed
- [ ] Candidate cannot see refactor branch during interview

## 🏁 Ready?

```bash
# Start here:
cat QUICK_START.md

# Then:
cat HANDOFF.md | less  # (or open in your editor)

# When ready to code:
cat CODE_TEMPLATES.md
```

---

**Good luck! The previous agent set up all the infrastructure. You just need to implement the C# code following the templates. 🚀**
