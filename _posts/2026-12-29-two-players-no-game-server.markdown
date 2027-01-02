---
layout: post
title:  "Two players, no game server"
description: "How co-op works in my browser game: one player's browser runs it, and a small relay passes the messages."
date:   2026-12-29 12:00:00 -0800
categories: projects
tags: games networking cloudflare
comments: true
---

[Acute Peril](https://acute-peril.ericschwabe.com) is a neon arena shooter that runs in the browser. You are a triangle, and everything else wants you gone. It started as a single-player game that needed no server at all, just a folder of static files.

Then I added co-op. The usual way to do that is to run the game on a server and have both players connect to it. That means a second place for the game to run, and something to pay for and look after. For a side project, I wanted less than that.

So there is no game server. One player's browser runs the game for both.

## Host, guest and relay

The player who starts a room is the host. Their browser runs everything: enemies, bosses, waves and the score. The friend who joins is the guest, and their browser draws what the host tells it to.

Something still has to connect the two. That is a small relay on Cloudflare. Each room is a [Durable Object](https://developers.cloudflare.com/durable-objects/), a tiny program that lives as long as the room does. It holds two connections and copies each player's messages to the other. It never looks inside them, and it stores nothing. The whole room is under a hundred lines of code, and most of those deal with people joining, leaving and coming back.

{% include diagram.html name="acute-peril-coop" width="602" height="842" alt="The host and the guest join a room, then send each other frames through it, up to 20 times a second each way. The host's browser runs the game and the guest's browser flies its own ship. If the guest drops out, the run pauses until they are back." %}

This diagram comes from the game's [architecture document](https://github.com/eschwabe/acute-peril-game/blob/main/docs/ARCHITECTURE.md#co-op), which covers the rest of the code too. The room is the relay, and a frame is one message.

Each side sends 20 messages a second. The host's message lists every moving thing in the arena at 13 bytes each, so 60 enemies and shots take less than a kilobyte.

## Waiting for the network feels terrible

The simple version of this design has a problem. If the guest's browser only draws, then every key press has to travel to the host and back before the ship moves. In a game about dodging, even a tenth of a second of that is too much.

So the guest's browser does two jobs itself. It flies the guest's ship, and it decides what that ship and its shots hit. When the guest shoots an enemy, it explodes on their screen right away. The host hears about it a moment later and updates the real game.

This means the host trusts whatever the guest says. In a competitive game that would be an open door for cheating. Here the two players are friends on the same side, so I took the simpler code.

It also means the two screens never match exactly. A few details keep that from showing:

- **An enemy the guest has destroyed stays gone.** The host's next few messages still include it, because the host hasn't heard yet. The guest's browser remembers what it destroyed and skips those.
- **Damage only goes down.** An enemy's health on the guest's screen is the lower of the two counts, so a late message can't heal it.
- **Each player dodges what they can see.** Your ship is only hit by something that touched it on your own screen.

## Drawing the past

Messages don't arrive evenly. Drawing each one as it lands makes everything stutter.

The fix is to draw the other player's world a tenth of a second late. By then the next message has usually arrived, so the browser can move everything smoothly from one position to the next. If a message is late, the friend's ship keeps going in the same direction for up to 150 milliseconds, then stops and waits.

That needs both browsers to agree on the time, and their clocks don't. Rather than sync them, each browser looks at the last 60 messages and finds the one that arrived with the least delay. That one gives the best estimate of the difference between the clocks.

## When someone disappears

Phones lock. Wi-Fi drops. People switch apps to send their friend the room code.

When the connection drops, the run pauses and the browser tries again every second and a half, for up to 90 seconds. The host's browser has a random key, so while the guest waits, a stranger with the room code can't take the host's place. A guest who returns gets their upgrades back. A host who loses their guest can also carry on alone.

The one thing it can't survive is the host quitting. The game lives in their browser, so it ends when they leave.

## What it costs

This fits in Cloudflare's free plan. The plan allows 100,000 requests a day, and [20 incoming messages count as one](https://developers.cloudflare.com/durable-objects/platform/pricing/). Two players, each sending 20 messages a second, use two requests a second between them. That comes to almost 14 hours of play a day. An open room that is waiting for a friend goes to sleep and costs nothing.

If the limit runs out, the game says so and single-player keeps working.

## What I'd change

Messages take a detour through Cloudflare, even when both players are in the same room. The browsers could talk to each other directly instead, which would cut the delay and the usage. It is also more work to get right, so I'm leaving it until the delay or the usage becomes a problem.

If you're building something small for two people who trust each other, I'd start here. Let one browser be in charge, let each player own what they can feel, and keep the server too simple to break.

You can [play it with a friend](https://acute-peril.ericschwabe.com) or [read the code](https://github.com/eschwabe/acute-peril-game). The interesting parts are in `src/net`.
