package com.exploreworld.auth;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * İsteği gönderen kişinin ağ adresi. Render'ın önünde Cloudflare var ve gerçek adresi kendi başlığında
 * iletir; dışarıdan gönderilen aynı adlı başlığın üstüne yazar. Başka bir yerde yayınlanırsa
 * VISITOR_ADDRESS_HEADER boş bırakılmalı, yoksa istemci adresini uydurabilir.
 */
@Component
public class VisitorAddress {

    private final String header;

    public VisitorAddress(@Value("${app.visitor-address-header:}") String header) {
        this.header = header.strip();
    }

    public String of(HttpServletRequest request) {
        String address = header.isEmpty() ? null : request.getHeader(header);
        return address == null || address.isBlank() ? request.getRemoteAddr() : address.strip();
    }
}
