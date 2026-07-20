# Roblox Player Profile System

A server-side player data management system for Roblox built using **ProfileStore** and **ReplicaService**. This module provides secure profile loading, session management, automatic replication, and synchronization of player data between the server and clients.

## Features

* 💾 Persistent player data using **ProfileStore**
* 🔄 Automatic data replication with **ReplicaService**
* 🔒 Session locking to prevent duplicate profile access
* 👤 GDPR-compliant user ID registration
* 🛠️ Automatic profile reconciliation for new data fields
* 📡 Server-to-client synchronized player data
* 🚪 Safe profile cleanup when players leave
* 📊 Automatic `leaderstats` initialization

## How It Works

When a player joins:

1. A profile session is created using the player's UserId.
2. Missing data fields are automatically reconciled.
3. A Replica is created to synchronize profile data with clients.
4. The player's profile is stored inside the `PlayerProfileContainer`.
5. Leaderstats are initialized.

When a player leaves:

* The Replica is destroyed.
* The profile session is safely ended.
* Session locks are released to prevent data corruption.

If a profile session unexpectedly ends while the player is still in-game, the player is automatically kicked to protect data integrity.

## Dependencies

* ProfileStore
* ReplicaService

## Folder Structure

```text
ReplicatedStorage
└── Shared
    └── Utilities
        └── PlayerProfileSystem
            ├── ProfileStruct
            └── PlayerProfileContainer

ReplicatedStorage
└── Packages
    └── ProfileStore

ServerScriptService
└── ReplicaService
```

## Use Cases

This system is suitable for games that require persistent player progression, including:

* Inventory systems
* Currency and economy
* Player statistics
* Levels and experience
* Save data
* Unlockables and achievements
* Gamepasses

## Technologies

* Luau
* Roblox Studio
* ProfileStore
* ReplicaService
