package com.exploreworld.trip;

import com.exploreworld.user.User;
import com.exploreworld.user.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.security.SecureRandom;
import java.util.Base64;

/** Gezinin linkle paylaşılması: linki açma, kapatma ve linkten geziyi okuma. */
@Service
public class TripShareService {

    private static final int CODE_BYTES = 16; // 128 bit: denenerek bulunamaz

    private final TripRepository trips;
    private final UserRepository users;
    private final SecureRandom random = new SecureRandom();

    public TripShareService(TripRepository trips, UserRepository users) {
        this.trips = trips;
        this.users = users;
    }

    @Transactional
    public TripResponse open(Long userId, Long tripId) {
        Trip trip = findTrip(userId, tripId);
        if (trip.getShareCode() == null) {
            trip.setShareCode(newCode());
        }
        return TripResponse.from(trip);
    }

    @Transactional
    public TripResponse close(Long userId, Long tripId) {
        Trip trip = findTrip(userId, tripId);
        trip.setShareCode(null);
        return TripResponse.from(trip);
    }

    @Transactional(readOnly = true)
    public SharedTripResponse read(String code) {
        Trip trip = trips.findByShareCode(code)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Bu gezi artık paylaşılmıyor"));
        String sharedBy = users.findById(trip.getUserId()).map(User::getDisplayName).orElse(null);
        return SharedTripResponse.from(trip, sharedBy);
    }

    private Trip findTrip(Long userId, Long tripId) {
        return trips.findByIdAndUserId(tripId, userId)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Seyahat bulunamadı"));
    }

    private String newCode() {
        byte[] bytes = new byte[CODE_BYTES];
        random.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }
}
