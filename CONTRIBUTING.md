LSU EcoCAR PCM — Repository Contribution Guidelines


Purpose

This repository supports collaborative development, simulation, testing, and documentation of the LSU EcoCAR Cherokee MATLAB/Simulink vehicle model.

These guidelines apply to all authorized contributors and are intended to maintain a stable, organized model throughout the EcoCAR project.



1. Branching and Version Control

The main branch represents the team's approved working version of the model.

Contributors must not commit or push directly to main.

Create a separate branch for each task, bug fix, or model change.

Use descriptive branch names such as fix/battery-variant, feature/torque-control, or docs/update-onboarding.

Keep changes focused on the assigned task.



2. Pull Requests and Reviews

All changes must be submitted through a pull request targeting main.

At least one designated reviewer must approve changes before merging.

The contributor must describe what changed, why it changed, and how it was tested.

Reviewers should inspect the modified files, discuss concerns, and verify relevant simulation results.

Only authorized PCM leads or designated maintainers should merge approved pull requests.

These rules are team policy. Some restrictions cannot be automatically enforced on the current GitHub Free private repository.



3. MATLAB/Simulink File Coordination

Only one contributor should edit a particular .slx file at a time.

Before modifying a Simulink model, announce the file and planned changes in the PCM Microsoft Teams channel.

Contributors must coordinate with other members to avoid simultaneous model edits.

Release the file for other contributors after the relevant changes have been merged or coordinated.

Do not resolve complex Simulink merge conflicts without consulting a PCM lead.




4. Generated Files and Source Control

Follow the repository's .gitignore and .gitattributes settings.

Do not commit temporary simulation files, cache directories, compiled MEX binaries, or generated build outputs unless explicitly approved.

Keep required MATLAB scripts, Simulink models, data dictionaries, project definitions, and test files under version control.

Do not commit confidential OEM, Stellantis, or other restricted project information unless its storage and sharing are explicitly approved.



5. Commit Messages

Each commit must include a short, descriptive message explaining the change.

Examples:

Fix battery variant selection

Update electric machine parameter documentation

Add propulsion power analysis script

Correct model initialization issue

Avoid vague commit messages such as changes, update, or fixed stuff.



6. Simulation and Testing

Before requesting a pull-request review, contributors should:

Verify that the MATLAB project opens correctly.

Run relevant simulations or tests when applicable.

Check for model initialization errors and unexpected warnings.

Document the tests performed and their results.

Explain any tests that could not be completed.

A successful merge does not automatically mean a model has been validated against the official EcoCAR baseline.



7. Documentation

Contributors must update relevant documentation when modifying:

Model setup and dependencies

Battery or propulsion-system variants

Controller parameters or calibration

Simulation procedures

Team development workflows

The repository README and PCM onboarding guide should remain consistent with the approved model configuration.



8. Contributor Responsibilities

Each contributor is responsible for keeping their working branch organized, communicating model changes, following repository security requirements, and coordinating with the PCM team.

Questions regarding repository permissions, model conflicts, or proposed changes should be directed to the PCM team maintainer or designated reviewer.
