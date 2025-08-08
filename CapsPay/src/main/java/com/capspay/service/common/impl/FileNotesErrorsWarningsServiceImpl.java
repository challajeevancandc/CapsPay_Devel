package com.capspay.service.common.impl;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.NoteDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.common.FileNotesErrorsWarningsDto;
import com.capspay.dto.common.ImportErrorsDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.model.batch.FileInput;
import com.capspay.model.common.ImportErrors;
import com.capspay.model.common.Note;
import com.capspay.service.common.FileNotesErrorsWarningsService;
import com.capspay.utils.CommonUtil;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

@Service(value = "fileNotesErrorsWarningsService")
@Transactional
public class FileNotesErrorsWarningsServiceImpl implements FileNotesErrorsWarningsService {

    @Autowired
    CommonDao commonDao;

    @Autowired
    BatchDao batchDao;

    @Autowired
    NoteDao noteDao;

    @Override
    public void saveFileNotesErrorsWarnings(FileNotesErrorsWarningsDto fileNotesErrorsWarningsDto) throws Exception{
        try{
            if(fileNotesErrorsWarningsDto == null){
                return;
            }
            Long fileInputId = null;
            if (!EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(fileNotesErrorsWarningsDto.getFileReferenceId()))) {

                FileInput fileInput = new FileInput();
                if ("BATCH".equalsIgnoreCase(fileNotesErrorsWarningsDto.getSourceType())
                        && !EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(fileNotesErrorsWarningsDto.getFileReferenceId()))) {
                    fileInput.setUploadFileName(fileNotesErrorsWarningsDto.getFileName());
                    fileInput.setFileReferenceId(fileNotesErrorsWarningsDto.getFileReferenceId());
                    fileInput.setBatchId(fileNotesErrorsWarningsDto.getBatchId());
                    fileInput.setIsReviewed(0);
                    fileInput.setFileType(fileNotesErrorsWarningsDto.getFileType());
                    fileInput.setFileInputReceived(null);
                    fileInput.setIsFileUploadInProgress(0);
                    fileInput.setIsReceivedEmptyInput(0);
                    fileInput.setProjectId(fileNotesErrorsWarningsDto.getProjectId());
                    fileInput.setPackageTrackingId(null);
                    fileInput.setCreatedBy(fileNotesErrorsWarningsDto.getUpdateUser());
                    fileInput.setCreatedOn(new Date());
                    fileInput.setIsDeleted(0);
                    fileInput.setWorkSheetName(fileNotesErrorsWarningsDto.getWorkSheetName());
                    fileInput.setFileFormat(fileNotesErrorsWarningsDto.getFileFormat());
                    fileInput = commonDao.saveFileInputData(fileInput);
                    fileInputId = fileInput.getFileInputId();
                }
            }

            if(fileNotesErrorsWarningsDto.getNotes() != null && !fileNotesErrorsWarningsDto.getNotes().isEmpty()) {
                if ("BATCH".equalsIgnoreCase(fileNotesErrorsWarningsDto.getSourceType())) {
                    String notes = fileNotesErrorsWarningsDto.getNotes().get(0);
                    List<NoteDto> notesList = noteDao.getNoteList(fileNotesErrorsWarningsDto.getParentTable(), fileNotesErrorsWarningsDto.getSourceId().intValue());
                    if (notesList != null && !notesList.isEmpty()) {
                        NoteDto noteDto = notesList.get(0);
                        Note note = new Note();
                        BeanUtils.copyProperties(noteDto, note);

                        if (!EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(notes))) {
                            note.setNote(notes);
                            note.setUpdateCount(CommonUtil.nullCheck(noteDto.getUpdateCount()) + 1);
                            note.setUpdateUser(fileNotesErrorsWarningsDto.getUpdateUser());
                            note.setUpdateDatetime(new Date());
                        } else {
                            note.setDeleted(1);
                            note.setUpdateCount(CommonUtil.nullCheck(noteDto.getUpdateCount()) + 1);
                            note.setUpdateUser(fileNotesErrorsWarningsDto.getUpdateUser());
                            note.setUpdateDatetime(new Date());
                        }
                        noteDao.saveOrUpdateNote(note);

                    } else if (!EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(notes))) {
                        Note note = new Note();
                        note.setDeleted(0);
                        note.setNote(notes);
                        note.setParentTable(fileNotesErrorsWarningsDto.getParentTable());
                        note.setUpdateCount(0);
                        note.setUpdateUser(fileNotesErrorsWarningsDto.getUpdateUser());
                        note.setUpdateDatetime(new Date());
                        note.setParentKey(fileNotesErrorsWarningsDto.getSourceId());
                        note.setIsShowOnInvoice(0);
                        noteDao.saveOrUpdateNote(note);
                    }
                } else {
                    for (String noteText : fileNotesErrorsWarningsDto.getNotes()) {
                        if (!EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(noteText))) {
                            Note note = new Note();
                            note.setDeleted(0);
                            note.setNote(noteText);
                            note.setParentTable(fileNotesErrorsWarningsDto.getParentTable());
                            note.setUpdateCount(0);
                            note.setUpdateUser(fileNotesErrorsWarningsDto.getUpdateUser());
                            note.setUpdateDatetime(new Date());
                            note.setParentKey(fileNotesErrorsWarningsDto.getSourceId());
                            note.setIsShowOnInvoice(0);
                            noteDao.saveOrUpdateNote(note);
                        }
                    }
                }
            }

            List<ImportErrorsDto> warnings = commonDao.getImportErrorsList(fileNotesErrorsWarningsDto.getSourceId(), fileNotesErrorsWarningsDto.getSourceType(), "W");

            if (warnings != null && !warnings.isEmpty()) {
                ImportErrorsDto warning = warnings.get(0);
                ImportErrors importErrors = new ImportErrors();
                BeanUtils.copyProperties(warning, importErrors);

                if(!EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(fileNotesErrorsWarningsDto.getWarnings()))){
                    importErrors.setMsg(fileNotesErrorsWarningsDto.getWarnings());
                    importErrors.setUpdateCount(CommonUtil.nullCheck(warning.getUpdateCount()) + 1);
                    importErrors.setUpdatedBy(fileNotesErrorsWarningsDto.getUpdateUser());
                    importErrors.setUpdatedOn(new Date());
                }else{
                    importErrors.setIsDeleted(1);
                    importErrors.setUpdateCount(CommonUtil.nullCheck(warning.getUpdateCount()) + 1);
                    importErrors.setUpdatedBy(fileNotesErrorsWarningsDto.getUpdateUser());
                    importErrors.setUpdatedOn(new Date());
                }
                commonDao.saveOrUpdateImportErrors(importErrors);

            }else if (!EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(fileNotesErrorsWarningsDto.getWarnings()))) {
                ImportErrors importErrors = new ImportErrors();

                importErrors.setSourceId(fileNotesErrorsWarningsDto.getSourceId());
                importErrors.setSourceType(fileNotesErrorsWarningsDto.getSourceType());
                importErrors.setFileInputId(fileInputId);
                importErrors.setSeverity("W");
                importErrors.setMsg(fileNotesErrorsWarningsDto.getWarnings());
                importErrors.setIsResolved(0);
                importErrors.setIsDeleted(0);
                importErrors.setCreatedOn(new Date());
                importErrors.setCreatedBy(fileNotesErrorsWarningsDto.getUpdateUser());
                importErrors.setUpdateCount(0);

                commonDao.saveOrUpdateImportErrors(importErrors);
            }

            List<ImportErrorsDto> errors = commonDao.getImportErrorsList(fileNotesErrorsWarningsDto.getSourceId(), fileNotesErrorsWarningsDto.getSourceType(), "E");

            if (errors != null && !errors.isEmpty()) {
                ImportErrorsDto error = errors.get(0);
                ImportErrors importErrors = new ImportErrors();
                BeanUtils.copyProperties(error, importErrors);

                if(!EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(fileNotesErrorsWarningsDto.getErrors()))){
                    importErrors.setMsg(fileNotesErrorsWarningsDto.getErrors());
                    importErrors.setUpdateCount(CommonUtil.nullCheck(error.getUpdateCount()) + 1);
                    importErrors.setUpdatedBy(fileNotesErrorsWarningsDto.getUpdateUser());
                    importErrors.setUpdatedOn(new Date());
                }else{
                    importErrors.setIsDeleted(1);
                    importErrors.setUpdateCount(CommonUtil.nullCheck(error.getUpdateCount()) + 1);
                    importErrors.setUpdatedBy(fileNotesErrorsWarningsDto.getUpdateUser());
                    importErrors.setUpdatedOn(new Date());
                }
                commonDao.saveOrUpdateImportErrors(importErrors);
            }else if (!EMPTY_STRING.equals(CommonUtil.emptyIfNullOrLiteralNull(fileNotesErrorsWarningsDto.getErrors()))) {
                ImportErrors importErrors = new ImportErrors();

                importErrors.setSourceId(fileNotesErrorsWarningsDto.getSourceId());
                importErrors.setSourceType(fileNotesErrorsWarningsDto.getSourceType());
                importErrors.setFileInputId(fileInputId);
                importErrors.setSeverity("E");
                importErrors.setMsg(fileNotesErrorsWarningsDto.getErrors());
                importErrors.setIsResolved(0);
                importErrors.setIsDeleted(0);
                importErrors.setCreatedOn(new Date());
                importErrors.setCreatedBy(fileNotesErrorsWarningsDto.getUpdateUser());
                importErrors.setUpdateCount(0);

                commonDao.saveOrUpdateImportErrors(importErrors);
            }
        }catch (Exception ex){
            commonDao.saveAPILog("saveFileErrorsAndWarnings", "Exception",
                    "Error in saving file input errors and warnings for "+fileNotesErrorsWarningsDto.getSourceType()+" with source ID "
                            +fileNotesErrorsWarningsDto.getSourceId(),fileNotesErrorsWarningsDto.getUpdateUser()+"");
        }
    }
}
