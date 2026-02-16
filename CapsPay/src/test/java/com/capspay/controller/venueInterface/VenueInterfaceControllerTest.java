package com.capspay.controller.venueInterface;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.*;

@ExtendWith(MockitoExtension.class)
class VenueInterfaceControllerTest {


    @InjectMocks
    private VenueInterfaceController controller;

    @Test
    void returnStatusEnumValues() {
        VenueInterfaceController.ReturnStatus[] values = VenueInterfaceController.ReturnStatus.values();

        assertNotNull(values);
        assertEquals(2, values.length);
        assertEquals("SUCCESSFUL_SUBMISSION", values[0].name());
        assertEquals("FAIL_SUBMISSION", values[1].name());
    }

    @Test
    void returnStatusValueOf() {
        VenueInterfaceController.ReturnStatus status =
            VenueInterfaceController.ReturnStatus.valueOf("SUCCESSFUL_SUBMISSION");

        assertNotNull(status);
        assertEquals(VenueInterfaceController.ReturnStatus.SUCCESSFUL_SUBMISSION, status);
    }

    @Test
    void returnStatusFailSubmission() {
        VenueInterfaceController.ReturnStatus status =
            VenueInterfaceController.ReturnStatus.valueOf("FAIL_SUBMISSION");

        assertNotNull(status);
        assertEquals(VenueInterfaceController.ReturnStatus.FAIL_SUBMISSION, status);
    }

    @Test
    void returnStatusEquality() {
        VenueInterfaceController.ReturnStatus status1 = VenueInterfaceController.ReturnStatus.SUCCESSFUL_SUBMISSION;
        VenueInterfaceController.ReturnStatus status2 = VenueInterfaceController.ReturnStatus.SUCCESSFUL_SUBMISSION;

        assertEquals(status1, status2);
    }

    @Test
    void returnStatusValueOfInvalidName() {
        assertThrows(IllegalArgumentException.class, () ->
            VenueInterfaceController.ReturnStatus.valueOf("INVALID_STATUS"));
    }

    @Test
    void returnStatusValueOfNull() {
        assertThrows(NullPointerException.class, () ->
            VenueInterfaceController.ReturnStatus.valueOf(null));
    }

    @Test
    void returnStatusValueOfEmptyString() {
        assertThrows(IllegalArgumentException.class, () ->
            VenueInterfaceController.ReturnStatus.valueOf(""));
    }

    @Test
    void returnStatusValueOfLowerCase() {
        assertThrows(IllegalArgumentException.class, () ->
            VenueInterfaceController.ReturnStatus.valueOf("successful_submission"));
    }

    @Test
    void returnStatusValueOfWithSpaces() {
        assertThrows(IllegalArgumentException.class, () ->
            VenueInterfaceController.ReturnStatus.valueOf("SUCCESSFUL SUBMISSION"));
    }

    @Test
    void returnStatusNotEqual() {
        VenueInterfaceController.ReturnStatus status1 = VenueInterfaceController.ReturnStatus.SUCCESSFUL_SUBMISSION;
        VenueInterfaceController.ReturnStatus status2 = VenueInterfaceController.ReturnStatus.FAIL_SUBMISSION;

        assertNotEquals(status1, status2);
    }

    @Test
    void returnStatusToString() {
        VenueInterfaceController.ReturnStatus status = VenueInterfaceController.ReturnStatus.SUCCESSFUL_SUBMISSION;

        assertEquals("SUCCESSFUL_SUBMISSION", status.toString());
    }

    @Test
    void returnStatusOrdinal() {
        assertEquals(0, VenueInterfaceController.ReturnStatus.SUCCESSFUL_SUBMISSION.ordinal());
        assertEquals(1, VenueInterfaceController.ReturnStatus.FAIL_SUBMISSION.ordinal());
    }

    @Test
    void returnStatusValueOfWithSpecialCharacters() {
        assertThrows(IllegalArgumentException.class, () ->
            VenueInterfaceController.ReturnStatus.valueOf("SUCCESSFUL@SUBMISSION"));
    }

    @Test
    void returnStatusValueOfNumeric() {
        assertThrows(IllegalArgumentException.class, () ->
            VenueInterfaceController.ReturnStatus.valueOf("123"));
    }

    @Test
    void returnStatusHashCode() {
        VenueInterfaceController.ReturnStatus status1 = VenueInterfaceController.ReturnStatus.SUCCESSFUL_SUBMISSION;
        VenueInterfaceController.ReturnStatus status2 = VenueInterfaceController.ReturnStatus.SUCCESSFUL_SUBMISSION;

        assertEquals(status1.hashCode(), status2.hashCode());
    }

    @Test
    void returnStatusFailSubmissionToString() {
        VenueInterfaceController.ReturnStatus status = VenueInterfaceController.ReturnStatus.FAIL_SUBMISSION;

        assertEquals("FAIL_SUBMISSION", status.toString());
    }

    @Test
    void returnStatusCompareDifferentEnums() {
        VenueInterfaceController.ReturnStatus status = VenueInterfaceController.ReturnStatus.SUCCESSFUL_SUBMISSION;

        assertNotEquals(status, null);
        assertNotEquals(status, "SUCCESSFUL_SUBMISSION");
    }

    @Test
    void returnStatusEnumArrayNotNull() {
        VenueInterfaceController.ReturnStatus[] values = VenueInterfaceController.ReturnStatus.values();

        for (VenueInterfaceController.ReturnStatus value : values) {
            assertNotNull(value);
            assertNotNull(value.name());
        }
    }

    @Test
    void returnStatusValueOfMixedCase() {
        assertThrows(IllegalArgumentException.class, () ->
            VenueInterfaceController.ReturnStatus.valueOf("Successful_Submission"));
    }

    @Test
    void returnStatusNameMethod() {
        assertEquals("SUCCESSFUL_SUBMISSION", VenueInterfaceController.ReturnStatus.SUCCESSFUL_SUBMISSION.name());
        assertEquals("FAIL_SUBMISSION", VenueInterfaceController.ReturnStatus.FAIL_SUBMISSION.name());
    }

    @Test
    void controllerNotNull() {
        assertNotNull(controller);
    }

    @Test
    void testVenueInterfaceControllerInstantiation() {
        VenueInterfaceController newController = new VenueInterfaceController();
        assertNotNull(newController);
    }
}
