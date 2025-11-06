package com.capspay.service.eor.impl;

import com.capspay.Kafka.service.EorEmployeeEventProducerFPSProxy;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorEmployeeDao;
import com.capspay.dto.eor.EorEmployeeCorporationDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.model.eor.*;
import com.capspay.service.symmetry.SymmetryAddressVerificationService;
import com.capspay.service.symmetry.impl.AddressVerificationData;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.Arrays;
import java.util.Collections;
import java.util.Date;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.junit.jupiter.api.Assertions.assertThrows;
import org.apache.commons.lang3.StringUtils;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@DisplayName("EorEmployeeServiceImpl Tests")
class EorEmployeeServiceImplTest {

    @Mock
    private EorEmployeeDao eorEmployeeDao;

    @Mock
    private SymmetryAddressVerificationService addressVerificationService;

    @Mock
    private CommonDao commonDao;

    @Mock
    private EorEmployeeEventProducerFPSProxy eorEmployeeEventProducerFPSProxy;

    @InjectMocks
    private EorEmployeeServiceImpl eorEmployeeService;


    @Test
    @DisplayName("Should throw exception when corpName exceeds 45 characters")
    void testValidateEorEmployeeCorpData_corpNameExceedsMaxLength_shouldThrowException() {

        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId("123456789");
        corpDto.setCorpName(StringUtils.repeat("A", 46));
        corpDto.setAddress1("123 Main St");
        corpDto.setCity("New York");
        corpDto.setState("NY");
        corpDto.setCountry("US");
        corpDto.setZip("12345");

        // Act & Assert
        Exception exception = assertThrows(Exception.class, () ->
                eorEmployeeService.validateEorEmployeeCorpData(corpDto)
        );

        assertThat(exception.getMessage()).contains("'corpName' cannot exceed 45 characters");
    }

    @Test
    @DisplayName("Should pass validation when corpName is exactly 45 characters")
    void testValidateEorEmployeeCorpData_corpNameExactly45Characters_shouldPass() throws Exception {
        // Arrange
        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId("123456789");
        corpDto.setCorpName(StringUtils.repeat("A", 45));
        corpDto.setAddress1("123 Main St");
        corpDto.setCity("New York");
        corpDto.setState("NY");
        corpDto.setCountry("US");
        corpDto.setZip("12345");

        // Act
        String result = eorEmployeeService.validateEorEmployeeCorpData(corpDto);

        // Assert
        assertThat(result).isNull();
    }

    @Test
    @DisplayName("Should throw exception when corpName is blank")
    void testValidateEorEmployeeCorpData_corpNameBlank_shouldThrowException() {
        // Arrange
        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId("123456789");
        corpDto.setCorpName("");

        // Act & Assert
        Exception exception = assertThrows(Exception.class, () ->
                eorEmployeeService.validateEorEmployeeCorpData(corpDto)
        );

        assertThat(exception.getMessage()).contains("'corpName' is a required field");
    }

    @Test
    @DisplayName("Should handle null corpName without NullPointerException")
    void testValidateEorEmployeeCorpData_corpNameNull_shouldHandleGracefully() {
        // Arrange
        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId("123456789");
        corpDto.setCorpName(null); // Null

        // Act & Assert
        Exception exception = assertThrows(Exception.class, () ->
                eorEmployeeService.validateEorEmployeeCorpData(corpDto)
        );


        assertThat(exception.getMessage()).contains("'corpName' is a required field");
        assertThat(exception).isNotInstanceOf(NullPointerException.class);
    }

    @Test
    @DisplayName("Should pass both validations when corpName is valid")
    void testValidateEorEmployeeCorpData_corpNameValid_shouldPassBothValidations() throws Exception {
        // Arrange
        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId("123456789");
        corpDto.setCorpName("Valid Corporation Name Ltd");
        corpDto.setAddress1("123 Main St");
        corpDto.setCity("New York");
        corpDto.setState("NY");
        corpDto.setCountry("US");
        corpDto.setZip("12345");

        // Act
        String result = eorEmployeeService.validateEorEmployeeCorpData(corpDto);

        // Assert
        assertThat(result).isNull();
    }

    @Test
    @DisplayName("Should combine error messages when multiple fields are invalid")
    void testValidateEorEmployeeCorpData_multipleErrors_shouldCombineMessages() {
        // Arrange
        EorEmployeeCorporationDto corpDto = new EorEmployeeCorporationDto();
        corpDto.setFedId(null);
        corpDto.setCorpName(StringUtils.repeat("A", 50));
        corpDto.setAddress1(StringUtils.repeat("A", 55));
        corpDto.setCity("New York");
        corpDto.setState("NY");
        corpDto.setCountry("US");
        corpDto.setZip("12345");

        // Act & Assert
        Exception exception = assertThrows(Exception.class, () ->
                eorEmployeeService.validateEorEmployeeCorpData(corpDto)
        );

        assertThat(exception.getMessage())
                .contains("'fedId' is a required field")
                .contains(" | 'corpName' cannot exceed 45 characters")
                .contains(" | Corporation Address Line 1 shouldn't exceed 50 characters");
    }
}
