package com.exploreworld.auth;

import java.util.Optional;

/** Hesabın geçerli oturum sürümü. Hesap silindiyse boş döner. */
@FunctionalInterface
public interface SessionVersions {

    Optional<Integer> current(long userId);
}
