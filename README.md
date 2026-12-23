# Taskapp

An iPhone app for keeping track of what needs doing and when. Tasks are grouped by how soon they are due, and a calendar shows which days have something on them. Everything is saved on the phone, with no account needed.

| Tasks | Editing | Calendar | Dark mode |
| --- | --- | --- | --- |
| ![The task list, grouped into Overdue, Today, Coming up and Done](docs/screenshots/tasks.png) | ![Editing a task's title, note and due date](docs/screenshots/edit.png) | ![A month with dots on the days that have tasks](docs/screenshots/calendar.png) | ![The task list in dark mode](docs/screenshots/tasks-dark.png) |

## What it does

- **Groups tasks for you** into Overdue, Today, Coming up and Done
- **Add, edit, tick off and delete** tasks, each with a title, an optional note and a due date
- **Calendar view** with an orange dot on days with something left to do and a blue dot on days where everything is done
- **Add a task straight to a day** by picking it in the calendar
- **Remembers everything** after the app is closed
- **Light and dark mode**

## Run it

You need a Mac with Xcode 16 or newer. The app runs on iOS 17 and later.

1. Clone the repository: `git clone https://github.com/StaceyA132/Taskapp.git`
2. Open `Taskapp.xcodeproj` in Xcode.
3. Pick an iPhone simulator and press **Run** (⌘R).

To run it on your own iPhone, choose your team under **Signing & Capabilities** first.

## How it's built

SwiftUI, with no outside libraries.

| Folder | What's in it |
| --- | --- |
| `Taskapp/Models` | `TaskItem` is one task. `TaskStore` holds them all, saves them and sorts them into groups. |
| `Taskapp/Views` | The task list, the calendar, the editor and the colors |
| `TaskappTests` | Tests for saving, grouping and reading older data |
| `TaskappUITests` | Tests that tap through the app like a person would |

Tasks are stored as JSON in `UserDefaults`. Run the tests with **⌘U**.

## How it started

This began as a CodePath iOS course project built with UIKit and storyboards. One challenge back then was a black screen at launch, caused by the tab bar controller not being set as the initial view controller. I later rebuilt the app in SwiftUI. The original version is still in the [commit history](https://github.com/StaceyA132/Taskapp/tree/82771bd).

## License

    Copyright 2025 Stacey Annan

    Licensed under the Apache License, Version 2.0 (the "License");
    you may not use this file except in compliance with the License.
    You may obtain a copy of the License at

        http://www.apache.org/licenses/LICENSE-2.0

    Unless required by applicable law or agreed to in writing, software
    distributed under the License is distributed on an "AS IS" BASIS,
    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
    See the License for the specific language governing permissions and
    limitations under the License.
