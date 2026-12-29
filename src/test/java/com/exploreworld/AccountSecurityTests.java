package com.exploreworld;

import com.exploreworld.mail.MailSender;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** Oturum, deneme sınırı ve şifre yenileme akışları. ExploreworldApplicationTests gibi PostgreSQL ister. */
@SpringBootTest
@AutoConfigureMockMvc
class AccountSecurityTests {

    @Autowired
    private MockMvc mvc;

    @MockitoBean
    private MailSender mail;

    private final String email = UUID.randomUUID() + "@example.com";
    /** Her test ayrı bir ziyaretçi gibi davranır, sayaçlar karışmaz. */
    private final String address = UUID.randomUUID().toString();

    private ResultActions send(MockHttpServletRequestBuilder request, String body) throws Exception {
        return mvc.perform(request.header("CF-Connecting-IP", address)
                .contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private ResultActions login(String password) throws Exception {
        return send(post("/api/auth/login"), """
                {"email":"%s","password":"%s"}""".formatted(email, password));
    }

    private static String token(ResultActions result) throws Exception {
        return "Bearer " + JsonPath.<String>read(result.andExpect(status().isOk()).andReturn()
                .getResponse().getContentAsString(), "$.token");
    }

    private String registerAndLogin() throws Exception {
        send(post("/api/auth/register"), """
                {"email":"%s","password":"password1","displayName":"A"}""".formatted(email)).andExpect(status().isCreated());
        return token(login("password1"));
    }

    private void assertSession(String token, int expected) throws Exception {
        mvc.perform(get("/api/me").header("Authorization", token)).andExpect(status().is(expected));
    }

    @Test
    @DisplayName("şifre değişince eski oturum kapanır, dönen yeni oturum çalışır")
    void passwordChangeClosesOldSessions() throws Exception {
        String old = registerAndLogin();
        assertSession(old, 200);

        String fresh = token(send(put("/api/me/password").header("Authorization", old), """
                {"currentPassword":"password1","newPassword":"password2"}"""));

        assertSession(old, 401);
        assertSession(fresh, 200);
    }

    @Test
    @DisplayName("silinen hesabın oturumu hemen geçersizdir")
    void deletedAccountSessionRejected() throws Exception {
        String token = registerAndLogin();
        mvc.perform(delete("/api/me").header("Authorization", token)).andExpect(status().isNoContent());

        assertSession(token, 401);
    }

    @Test
    @DisplayName("10 yanlış şifreden sonra doğru şifre de bekletilir")
    void wrongPasswordsAreLimited() throws Exception {
        registerAndLogin();
        for (int i = 0; i < 10; i++) {
            login("yanlis").andExpect(status().isUnauthorized());
        }
        login("password1").andExpect(status().isTooManyRequests());
    }

    @Test
    @DisplayName("e-postaya giden kodla yeni şifre konur, kod bir kez geçer, eski oturum kapanır")
    void resetWithCode() throws Exception {
        when(mail.isReady()).thenReturn(true);
        String old = registerAndLogin();
        send(post("/api/auth/forgot-password"), """
                {"email":"%s"}""".formatted(email)).andExpect(status().isNoContent());
        ArgumentCaptor<String> text = ArgumentCaptor.forClass(String.class);
        verify(mail).send(eq(email), any(), text.capture());
        Matcher code = Pattern.compile("\\b[A-Z2-9]{8}\\b").matcher(text.getValue());
        assertThat(code.find()).isTrue();

        String body = """
                {"email":"%s","code":"%s","newPassword":"password3"}""";
        send(post("/api/auth/reset-password"), body.formatted(email, "AAAAAAAA")).andExpect(status().isBadRequest());
        String fresh = token(send(post("/api/auth/reset-password"), body.formatted(email, code.group().toLowerCase())));
        send(post("/api/auth/reset-password"), body.formatted(email, code.group())).andExpect(status().isBadRequest());

        assertSession(old, 401);
        assertSession(fresh, 200);
        login("password3").andExpect(status().isOk());
    }

    @Test
    @DisplayName("kayıtlı olmayan e-posta için aynı cevap döner, e-posta gitmez")
    void forgotUnknownEmail() throws Exception {
        when(mail.isReady()).thenReturn(true);
        send(post("/api/auth/forgot-password"), """
                {"email":"%s"}""".formatted(email)).andExpect(status().isNoContent());
        verify(mail, never()).send(any(), any(), any());
    }

    @Test
    @DisplayName("e-posta kurulmadıysa 503 döner")
    void forgotWithoutMail() throws Exception {
        send(post("/api/auth/forgot-password"), """
                {"email":"%s"}""".formatted(email)).andExpect(status().isServiceUnavailable());
    }
}
