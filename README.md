# FlipCheck AI

**"Shazam for Side Hustlers"** — Scan any thrift store find and instantly see its eBay resale value.

## The Problem
Thrift shoppers and resellers ("flippers") spend hours researching items manually on eBay to determine if something is worth buying. This friction kills the spontaneity of thrifting.

## The Solution
Point your phone at an item. FlipCheck AI identifies it using vision AI, searches real eBay "Sold" listings, and tells you the median resale price in under 5 seconds.

## Market Fit
- TikTok "side hustle" content has billions of views
- Thrift flipping is a $17.5B market (ThredUp 2024)
- Viral potential: "Watch me find $500 profit at Goodwill" videos

## Revenue Model
- **Freemium**: 3 free scans/day
- **Credits**: $0.99 for 10 scans
- **Pro**: $7.99/month unlimited scans + price alerts + historical data

## Tech Stack
- SwiftUI (iOS native)
- Gemini 2.0 Flash Vision API (item identification)
- eBay Browse API (sold listings)
- Local caching for common items

## MVP Features
1. Camera capture → AI identification
2. eBay sold price lookup
3. Profit calculator (scan price - thrift price = profit)
4. Scan history
5. Share results to social

## Build Time
~2.5 hours

## SideQuest Forge
Built as part of the Midnight App Factory — shipping apps while you sleep.
