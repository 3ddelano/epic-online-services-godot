---
title: EOSGContinuanceToken
sidebar_position: 0
description: "A token that finishes a login whose external credentials have no account yet."
custom_edit_url: https://github.com/3ddelano/epic-online-services-godot/blob/main/scripts/gen/classes.toml
---

# EOSGContinuanceToken

Class, defined in `src/eosg_continuance_token.h`, extends [`RefCounted`](https://docs.godotengine.org/en/stable/classes/class_refcounted.html). C#: `EOSG.ContinuanceToken`. Generated from `scripts/gen/classes.toml`.

Guide: [Authentication](../topics/authentication.md), [External logins](../topics/external-logins.md). High-level API: [HAuth](../heos/hauth.md).

A token that finishes a login whose external credentials have no account yet.

[`EOS.Connect.ConnectInterface.login()`](./connect.md#login) completes with [`EOS.Result.InvalidUser`](./enums.md#result) and a `continuance_token` when the credentials have no product user. Pass the token as `continuance_token` to [`EOS.Connect.ConnectInterface.create_user()`](./connect.md#create_user) or [`EOS.Connect.ConnectInterface.link_account()`](./connect.md#link_account). In the same way, [`EOS.Auth.AuthInterface.login()`](./auth.md#login) with an external account that has no Epic account returns one for [`EOS.Auth.AuthInterface.link_account()`](./auth.md#link_account). It has no methods, and it is only valid with the platform it came from. [`HAuth`](../heos/hauth.md) handles this for you.
