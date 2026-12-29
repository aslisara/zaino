package com.exploreworld.auth;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
class JdbcSessionVersions implements SessionVersions {

    private final JdbcTemplate jdbc;

    JdbcSessionVersions(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<Integer> current(long userId) {
        return jdbc.queryForList("SELECT session_version FROM users WHERE id = ?", Integer.class, userId)
                .stream().findFirst();
    }
}
