package com.exploreworld.trip;

import com.exploreworld.user.User;
import com.exploreworld.user.UserRepository;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDate;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class TripShareServiceTest {

    private static final Long USER_ID = 10L;
    private static final Long TRIP_ID = 1L;

    @Mock
    private TripRepository trips;

    @Mock
    private UserRepository users;

    @InjectMocks
    private TripShareService service;

    private Trip ownTrip() {
        Trip trip = new Trip(USER_ID, "Roma Gezisi", "Roma", "İtalya");
        trip.addDay(1).addStop("Kolezyum", 41.89, 12.49, "Sabah erken");
        when(trips.findByIdAndUserId(TRIP_ID, USER_ID)).thenReturn(Optional.of(trip));
        return trip;
    }

    @Test
    @DisplayName("open: tahmin edilemez bir kod üretir, ikinci çağrıda aynı kod kalır")
    void open_isStable() {
        ownTrip();

        String first = service.open(USER_ID, TRIP_ID).shareCode();

        assertThat(first).matches("[A-Za-z0-9_-]{22}");
        assertThat(service.open(USER_ID, TRIP_ID).shareCode()).isEqualTo(first);
    }

    @Test
    @DisplayName("close: kapatıp yeniden açınca eski link geri gelmez")
    void close_thenOpen_givesNewCode() {
        ownTrip();
        String first = service.open(USER_ID, TRIP_ID).shareCode();

        assertThat(service.close(USER_ID, TRIP_ID).shareCode()).isNull();
        assertThat(service.open(USER_ID, TRIP_ID).shareCode()).isNotNull().isNotEqualTo(first);
    }

    @Test
    @DisplayName("open: başkasının gezisi paylaşılamaz (404)")
    void open_otherUsersTrip() {
        when(trips.findByIdAndUserId(TRIP_ID, 99L)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.open(99L, TRIP_ID))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        e -> assertThat(e.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND));
    }

    @Test
    @DisplayName("read: linkteki geziyi paylaşanın adıyla döner")
    void read_returnsTrip() {
        Trip trip = new Trip(USER_ID, "Roma Gezisi", "Roma", "İtalya");
        trip.setStartDate(LocalDate.of(2027, 5, 14));
        trip.addDay(1).addStop("Kolezyum", 41.89, 12.49, "Sabah erken");
        when(trips.findByShareCode("kod")).thenReturn(Optional.of(trip));
        when(users.findById(USER_ID)).thenReturn(Optional.of(new User("a@b.c", "hash", "Deniz")));

        SharedTripResponse shared = service.read("kod");

        assertThat(shared.sharedBy()).isEqualTo("Deniz");
        assertThat(shared.days().getFirst().date()).isEqualTo(LocalDate.of(2027, 5, 14));
        assertThat(shared.days().getFirst().stops().getFirst().name()).isEqualTo("Kolezyum");
    }

    @Test
    @DisplayName("read: bilinmeyen ya da kapatılmış link 404 döner")
    void read_unknown() {
        when(trips.findByShareCode("yok")).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.read("yok"))
                .isInstanceOfSatisfying(ResponseStatusException.class,
                        e -> assertThat(e.getStatusCode()).isEqualTo(HttpStatus.NOT_FOUND));
    }
}
