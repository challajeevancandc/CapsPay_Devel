package com.capspay.service.client.impl;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.core.env.Environment;

import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.client.ClientDto;
import com.capspay.service.client.ClientCoordinatorService;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.StudioPlusUserService;
import com.capspay.utils.EmailService;

/**
 * Unit tests for ClientServiceImpl.getClientByClientId method
 *
 * Tests cover various scenarios including:
 * - Successful retrieval of client
 * - Client not found (null return)
 * - DAO throwing exceptions
 * - Edge cases with different client IDs
 */
@ExtendWith(MockitoExtension.class)
public class ClientServiceImplTest {

    @Mock
    private ClientDao clientDao;

    @Mock
    private ProjectDao projectDao;

    @Mock
    private StudioPlusOrganizationService studioPlusOrganizationService;

    @Mock
    private StudioPlusUserService studioPlusUserService;

    @Mock
    private Environment environment;

    @Mock
    private EmailService emailService;

    @Mock
    private ClientCoordinatorService coordinatorService;

    @Mock
    private CommonDao commonDao;

    @InjectMocks
    private ClientServiceImpl clientService;

    private ClientDto mockClientDto;

    @BeforeEach
    public void setUp() {
        // Initialize a mock ClientDto for testing
        mockClientDto = new ClientDto();
        mockClientDto.setClientId(100);
        mockClientDto.setClientName("Test Client");
        mockClientDto.setClientType("Production");
        mockClientDto.setClientTypeId(1);
        mockClientDto.setIsActive(1);
        mockClientDto.setEorId(5);
        mockClientDto.setClientParentId(10);
        mockClientDto.setFeinNumber("12-3456789");
        mockClientDto.setAmCustomerNum("AM-12345");
        mockClientDto.setExternalClientId("EXT-100");
    }

    @Test
    public void testGetClientByClientId_Success_ClientFound() throws Exception {
        // Arrange
        Integer clientId = 100;
        when(clientDao.getClientByClientId(clientId)).thenReturn(mockClientDto);

        // Act
        ClientDto result = clientService.getClientByClientId(clientId);

        // Assert
        assertNotNull(result);
        assertEquals(clientId, result.getClientId());
        assertEquals("Test Client", result.getClientName());
        assertEquals("Production", result.getClientType());
        assertEquals(Integer.valueOf(1), result.getClientTypeId());
        assertEquals(Integer.valueOf(1), result.getIsActive());
        assertEquals(Integer.valueOf(5), result.getEorId());
        assertEquals(Integer.valueOf(10), result.getClientParentId());
        assertEquals("12-3456789", result.getFeinNumber());
        assertEquals("AM-12345", result.getAmCustomerNum());
        assertEquals("EXT-100", result.getExternalClientId());

        verify(clientDao, times(1)).getClientByClientId(clientId);
    }

    @Test
    public void testGetClientByClientId_Success_ClientNotFound_ReturnsNull() throws Exception {
        // Arrange
        Integer clientId = 999;
        when(clientDao.getClientByClientId(clientId)).thenReturn(null);

        // Act
        ClientDto result = clientService.getClientByClientId(clientId);

        // Assert
        assertNull(result);
        verify(clientDao, times(1)).getClientByClientId(clientId);
    }



    @Test
    public void testGetClientByClientId_Error_DaoThrowsException() {
        // Arrange
        Integer clientId = 100;
        String errorMessage = "Database connection failed";
        when(clientDao.getClientByClientId(clientId))
                .thenThrow(new RuntimeException(errorMessage));

        // Act & Assert
        assertThatThrownBy(() -> clientService.getClientByClientId(clientId))
                .isInstanceOf(RuntimeException.class)
                .hasMessage(errorMessage);

        verify(clientDao, times(1)).getClientByClientId(clientId);
    }


}

