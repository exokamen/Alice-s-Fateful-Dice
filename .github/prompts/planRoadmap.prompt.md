## Plan: Post-Release Feature Roadmap

Prioritized expansion roadmap for Alice's Fateful Dice, covering new game systems, mechanics, and UI features to implement after the initial Google Play release. Features grouped by phase with architectural considerations for scaling state management and widget reusability.

### Phase 1: Core Feature Expansion (3-6 months)

1.  **Inspiration/Guidance Dice for D20 & Checks**
    
    -   Add optional "Inspiration" die (d6 - d12 bonus, depending on PC level) to D20 rolls and ability checks
    -   Toggle state per roll; integrate into roll history with visual badge
    -   Implement in AppState; update d20_checks_widgets and roll_skill_checks_widgets
    -   UI: Add checkbox "Add Inspiration Die" below existing advantage/disadvantage
2.  **Deck of Many Things Page**
    
    -   Randomly draw from classic 13 or 22-card deck (or expandable custom decks)
    -   Display card image + description + mechanical effects in modal
    -   Store draw history per session
    -   UI: New page with deck visualization, draw button, effect log
    -   Minimal state overhead; self-contained feature
3.  **D&D Landing Page (Placeholder → Real Content)**
    
    -   Replace current placeholder with quick-access tiles for D20, Skills, Damage
    -   Add "Quick Stats" widget showing recent roll patterns
    -   Add homebrew/campaign quick-links (future expansion)
    -   Minimal implementation; improves UX

### Phase 2: New Game Systems (6-12 months)

4.  **Dragonlance Campaign Setting (D&D variant)**
    
    -   Extend D&D with dragonlance-specific mechanics (dragon fear checks, etc.)
    -   Reuse D20 core; add new ability checks if needed
    -   Estimated effort: Low (leverage existing D20 infrastructure)
5.  **Shadowrun (5th Edition)**
    
    -   d6 pool system (roll N dice, count hits > 4)
    -   Threshold mechanic (target successes vs actual successes)
    -   New page + AppState methods (lower priority but higher complexity)
    -   Requires new Die pattern for dice pool
    -   Estimated effort: High (new paradigm, not single-result rolls)
6.  **Pathfinder 2e (d20 system)**
    
    -   d20 + d8 (damage focus) + condition tracking
    -   Critical success/failure on 10+ above/below DC
    -   Reuse D20 infrastructure heavily
    -   Estimated effort: Medium

### Phase 3: UI/UX Polish (Ongoing)

7.  **Roll Macros / Favorites**
    
    -   Save frequently-used roll combos (e.g., "Fireball = 8d6+2")
    -   Quick-access buttons in each game page
    -   Storage: AppState list or simple JSON serialization
    -   Estimated effort: Medium
8.  **Dark Mode Theme**
    
    -   Implement ThemeData toggle in AppState
    -   Minor design adjustments (green → darker palette)
    -   Estimated effort: Low
9.  **Roll Sharing / Screenshot Export**
    
    -   Save roll results as image with dice breakdown
    -   Share to social media or clipboard
    -   Uses flutter_screenshot or similar package
    -   Estimated effort: Medium

### Phase 4: Advanced Mechanics (Post-1.0)

10.  **Custom Dice & Game Rules**
     
     -   User-defined dice types (d30, d50) and roll formulas
     -   Homebrew game system builder
     -   Storage: Local JSON or Firebase backend
     -   Estimated effort: Very High
11.  **Campaign Manager / Session Tracking**
     
     -   Track multiple campaigns, characters, sessions
     -   Log rolls per character, auto-calculate statistics
     -   Long-term data persistence
     -   Estimated effort: Very High (requires backend)
12.  **Multiplayer / Online Sync**
     
     -   Real-time roll sharing with party members
     -   Firebase backend or custom server
     -   Out of scope for initial release
     -   Estimated effort: Very High

---

### Further Considerations

1.  ** [X] Architectural Refactoring Before Phase 2**
    
    -   Current AppState is monolithic (370 lines, growing)
    -   *Recommendation*: Refactor to modular game modules before adding Shadowrun (which needs different architecture for dice pools)
    -   Extract D20GameState, D100GameState, DaggerheartGameState classes
    -   Prevents AppState from becoming unmaintainable at 1,000+ lines
2.  **User Research Priorities**
    
    -   Poll community for most-requested game systems (Pathfinder? PF2e? OSR?)
    -   Gather feedback on Inspiration/Deck features post-launch
    -   Prioritize high-impact features over niche mechanics
3.  **Asset Pipeline for New Games**
    
    -   Dice animations: Consider pre-rendering Rive models for new dice types
    -   Game icons: Design consistent icon set for each game system
    -   Card assets: Source Deck of Many Things artwork (use public-domain or licensed)
4.  **Testing Strategy**
    
    -   Unit test roll logic before UI (advantage/disadvantage, dice pools)
    -   Separate game mechanics from state management for easier testing