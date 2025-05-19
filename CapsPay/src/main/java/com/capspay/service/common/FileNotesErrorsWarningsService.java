package com.capspay.service.common;

import com.capspay.dto.common.FileNotesErrorsWarningsDto;

public interface FileNotesErrorsWarningsService {
    void saveFileNotesErrorsWarnings(FileNotesErrorsWarningsDto fileNotesErrorsWarningsDto) throws Exception;
}
