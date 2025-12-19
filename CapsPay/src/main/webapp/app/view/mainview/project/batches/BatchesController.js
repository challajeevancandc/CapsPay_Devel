
/**
 * view controller of Batches view
 *
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.batches.BatchesController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.project-batches-viewctrl',
	requires : ['CapsPay.view.common.signatory.SignatorySearchWindow', 'CapsPay.view.common.note.NoteWindow', 'CapsPay.view.mainview.project.batches.CopyToDiffProjectWindow'],
	isChangeSubmit : 1,
	isChangeArrival : 1,

	addCount : 0,

	reportGroupId : null,
	isUpdateTimecardsTaxFrequency : false,
	isUpdateCheckPrintDateChanged : false,

	onFindSignatoryBtnClick : function(btn) {
		// To Open the Signatory search window
		var me = this;
		var batchSignatorySearchWindow = Ext.create('CapsPay.view.common.signatory.SignatorySearchWindow');
		var batchSignatorySearchViewController = batchSignatorySearchWindow.getController();
		// pass parent controller to pop up window
		batchSignatorySearchViewController.parentViewController = me;
	},

	onNotesBtnClick : function(btn) {
		var me = this;
		var batchNoteWindow = Ext.create('CapsPay.view.common.note.NoteWindow');
		var batchNoteController = batchNoteWindow.getController();
		var parentKey = me.lookupReference('batchNumber').getValue();
		var parentTable = 'BAT';
		batchNoteController.lookupReference('txtParentKey').setValue(parentKey);
		batchNoteController.lookupReference('txtParentTable').setValue(parentTable);
		var noteStore = batchNoteController.getStore('noteWindowList');
		noteStore.getProxy().setExtraParams({
			'parentKey' : parentKey,
			'parentTable' : parentTable
		});
		noteStore.load();
		// pass parent controller to pop up window
		batchNoteController.parentViewController = me;
	},

	openTimeCardDetail : function() {
		var me = this;
		me.onWorkBatchBtnClick();
	},

	// null, record.batchIdTo, record.batchType, record.projectId
	onWorkBatchBtnClick : function(btn) {
		// Write code here for Work Batch
		var me = this;
		var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
		var batchType = me.lookupReference('BatchTypeCmb').getValue();
		var batchNumber = null;
		batchNumber = me.lookupReference('batchNumber').getValue();
		headerBatchCombo.setValue(batchNumber);
		localStorage.setItem('batchId', batchNumber);
		Helper.removeDependentTabItem('isBatchHeaderDependent');
		Helper.setBatchId(batchNumber);
		Helper.setBatchType(batchType);
		headerController.getCurrentBatchDetail(Helper.getBatchId());
		var field = headerBatchCombo;
		headerController.loadClientAndProject(field);
		/*
		 * headerBatchCombo.setValue(batchNumber); localStorage.setItem('batchId', batchNumber); Helper.removeDependentTabItem('isBatchHeaderDependent'); Helper.setBatchId(batchNumber); Helper.setBatchType(batchType); headerController.openTimecardScreen();
		 */
	},

	onCopyTimeCardsBtnClick : function(isCopyDiffProject, diffBatch, batchType, copyWindowController) {
		var me = this;
		var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var headerBatchCombo = Helper.getCurrentBatchData();
		me.reportGroupId = headerProjectCombo.getSelectedRecord().get('reportGroupId');
		me.currentForm = me.lookupReference('batchesForm');
		me.currentGrid = me.lookupReference('batchesGrid');
		var batchesForm1 = me.lookupReference('batchesForm1').getValues();
		var batchesForm2 = me.lookupReference('batchesForm2').getValues();
		var formValues = batchesForm2;

		if (isCopyDiffProject == true) {
			formValues.batchIdTo = diffBatch;
		} else {
			formValues.batchIdTo = headerBatchCombo.batchId;
			var batchStatus = headerBatchCombo.batchStatus;
			if (batchStatus != 'Open') {
				Helper.showMessage("Error", "You cannot copy timecards into a batch that is not Open", Helper.COPY_OPERATION, Ext.MessageBox.ERROR);
				return false;
			}
		}
		if (formValues.batchIdTo != null && formValues.batchIdTo != undefined) {
			formValues.batchId = me.lookupReference('batchNumber').getValue();
			formValues.updateCount = batchesForm1.updateCount;
			formValues.batchStatus = me.lookupReference('batchStatus').getValue();
			formValues.batchDescription = batchesForm1.batchDescription;
			formValues.workStartDate = batchesForm1.workStartDate;
			formValues.dueDate = batchesForm1.dueDate;
			formValues.payDate = me.lookupReference('payDate').getValue();
			formValues.isAllowPremiumOT = batchesForm1.isAllowPremiumOT;
			isExternalUser = (Helper.isClientUser() || Helper.isExternalUser()) ? 1 :0;
			if (me.lookupReference('locationCmb').getSelectedRecord() != undefined && isExternalUser == 0) {
				formValues.locationId = me.lookupReference('locationCmb').getSelectedRecord().get('locationId');
			}
			if (me.lookupReference('locationCmbExternal').getSelectedRecord() != undefined && isExternalUser == 1) {
				formValues.locationId = me.lookupReference('locationCmbExternal').getSelectedRecord().get('locationId');
			}
			formValues.projectId = headerProjectCombo.getValue();

			formValues.isCopyCommand = true;
			formValues.deleted = 0;
			// code to copy record
			me.showCopyConfirmation('Are you sure you want to copy timecards from batch ' + formValues.batchId + ' to batch ' + formValues.batchIdTo + '?', 'Confirm', Helper.COPY_OPERATION, me.currentGrid, me.currentForm, formValues, copyWindowController);

		} else {
			Helper.showMessage("Error", "You must select a target batch in order to copy.", Helper.COPY_OPERATION, Ext.MessageBox.ERROR);
		}

	},

	showCopyConfirmation : function(confirmationMsg, title, operation, currentGrid, currentForm, formFieldValues, copyWindowController) {
		var me = this;
		Ext.Msg.show({
			title : (title != "") ? title : 'Confirm',
			msg : confirmationMsg,
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					me.showProgressWindow('Updating, please wait...', 'Updating...');
					// submiting the record
					me.copyTimecards(operation, currentGrid, currentForm, formFieldValues, copyWindowController);
				} else {
					return;
				}
			}
		});
	},

	copyTimecards : function(operation, currentGrid, currentForm, formValues, copyWindowController, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		var isClearReportGroup = false;
		if(me.lookupReference('batchStatus').getValue().toLowerCase() == 'Sent to GL'.toLowerCase() && (formValues.reportGroupId == '' || formValues.reportGroupId == undefined)){
			me.lookupReference('reportGroupCmb').setValue(me.reportGroupId );
			isClearReportGroup = true;
		}
		if (!currentForm.isValid()) {
			Ext.MessageBox.hide();
			return;
		}
		if(isClearReportGroup){
			me.lookupReference('reportGroupCmb').setValue('');
		}
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000,
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
					if (record != undefined) {
						// me.onWorkBatchBtnClick(null, record.batchIdTo, record.batchType, record.projectId);
						// Helper.showMessage("Info", "Timecards were copied Successfully.", Helper.COPY_OPERATION, Ext.MessageBox.INFO);
						var batchNumber = record.batchIdTo;
						var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];

						if (copyWindowController == null || copyWindowController == undefined || copyWindowController == false) {
							Ext.MessageBox.hide();
						} else {
							copyWindowController.getView().destroy(); // close copyToDifferentProject Window
							me.getView().destroy();// close Batches form
							Ext.MessageBox.hide();
							// Load target batch work batch
							headerBatchCombo.setValue(batchNumber);
							localStorage.setItem('batchId', batchNumber);
							Helper.removeDependentTabItem('isBatchHeaderDependent');
							Helper.setBatchId(batchNumber);
							Helper.setBatchType(record.batchType);
							var field = headerBatchCombo;
							headerController.loadClientAndProject(field);
						}
						//Refreshing worklist data
						var workListView = Ext.ComponentQuery.query('eor-worklist')[0];
						if (workListView != undefined) {
							var workListController = workListView.getController();
							if (workListController.getStore('workListDetails').getCount() > 0) {
								workListController.onRefreshBtnClick();
							}
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onCopyToDiffProjectsBtnClick : function(btn) {
		var me = this;
		var copyToDiffProjectWindow = Ext.create('CapsPay.view.mainview.project.batches.CopyToDiffProjectWindow');
		var copyToDiffProjectController = copyToDiffProjectWindow.getController();

		var batchNumber = me.lookupReference('batchNumber').getValue();
		var selectedTimecardMsg = 'You have selected to copy all the timecards from batch ' + batchNumber + ' to a batch in another project';
		copyToDiffProjectController.lookupReference('dspSelectedTimecardMsg').setText(selectedTimecardMsg);

		var batchTypeMsg = null;
		if (Helper.isClientUser) {
			batchTypeMsg = "The drop-down list shows open batches in other projects with the same batch-type, location, and work start date as this batch.";
		} else {
			batchTypeMsg = "The drop-down list shows open 'internal-only' batches in other projects (& clients) with the same batch-type, location, and work start date as this batch.";
		}
		copyToDiffProjectController.lookupReference('dspBatchTypeMsg').setText(batchTypeMsg);

		var bottomMsg = "When you click 'Copy', all the cards in batch " + batchNumber + " will be moved to the selected batch";
		copyToDiffProjectController.lookupReference('dspBottomMessage').setText(bottomMsg);

		// copyToDiffProjectController.lookupReference('txtSelectedBatchId').setValue(me.lookupReference('batchNumber').getValue());

		// To load batch combo in copy diff project
		var copyToDiffProjectComboStore = copyToDiffProjectController.getStore('targetedBatchComboList');
		copyToDiffProjectComboStore.getProxy().setExtraParams({
			'batchId' : batchNumber,
			'isOpenDiffProject' : true
		});
		copyToDiffProjectComboStore.load();
		// pass parent controller to pop up window
		copyToDiffProjectController.parentViewController = me;
	},

	onBatchViewRender : function() {
		var me = this;
		var isExternalUser = (Helper.isClientUser() || Helper.isExternalUser()) ? 1 :0;
		me.setShootDateField();
		if (Helper.isVenueClient()) {
			me.setForVenue();
		}
		if (!Helper.isClientUser()) {
			me.lookupReference('workLocationCol').setDisabled(true);
			me.lookupReference('locationCmbExternal').hide();
		}
		me.setFieldValues();
		me.showInternalFields(!Helper.isClientUser());
		me.setWorkStartDateLimit();

		if (Helper.getCurrentClientData().isHasOutstandingBalance == 1 && !Helper.isClientUser()) {
			me.lookupReference('showHasOutstandingMsg').show();
		}
		me.enableOrDisableButtons(false, true, true, true, true, true, true);
		if (Helper.isClientUser()) {
			me.lookupReference('batchesGrid').columnManager.headerCt.enableColumnHide = false;
			me.lookupReference('txtDueDate').hide();
			me.lookupReference('txtSubmittedDate').hide();
			me.lookupReference('txtArrivalDate').hide();
			me.lookupReference('txtArrivalTime').hide();
			me.lookupReference('tbDeleteBtn').hide();
			me.lookupReference('tbCopyToDiffProjectsBtn').hide();
			me.lookupReference('payrollSourceColumn').hide();
			me.lookupReference('batchTypeColumn').hide();
			me.lookupReference('notesColumn').hide();
			me.lookupReference('dueDateColumn').hide();
			me.lookupReference('payrollSourceCmb').hide();
			me.lookupReference('arrivalMethodCmb').hide();
			me.lookupReference('txtcheckPrintDate').hide();
			me.lookupReference('txtClientRequstedCheckDate').hide();
			var batchStatusListStore = me.getStore('batchStatusList');
			batchStatusListStore.remove(batchStatusListStore.getById('Submitted-ING'));
			batchStatusListStore.remove(batchStatusListStore.getById('In Progress-ING'));
			batchStatusListStore.remove(batchStatusListStore.getById('Completed-ING'));
			batchStatusListStore.remove(batchStatusListStore.getById('Error-ING'));
			me.lookupReference('taxFrequencyCombo').hide();
		}
		if (Helper.isProjectUser()) {
			me.lookupReference('searchBatchStatusCmb').setValue('Open');
			me.lookupReference('showBatchesCb').hide();
			me.lookupReference('payPremiumOvertimeCb').show();
			me.lookupReference('dspNote').show();
		}

		if (!Permission.isUserAuthorized('PaBatch', null)) {
			me.lookupReference('tbSaveBtn').hide();
			me.lookupReference('tbDeleteBtn').hide();
			me.lookupReference('tbCopyTimeCardsBtn').hide();
			me.lookupReference('tbCopyToDiffProjectsBtn').hide();
		}
		if (!Permission.isUserAuthorized('PaBatchCopyToDiffProj', null)) {
			me.lookupReference('tbCopyToDiffProjectsBtn').hide();
		}
		if(Helper.isClientUser()) {
			me.lookupReference('liveChecksOnly').hide();
		}

		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientType = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('clientType');
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var searchBatchStatus = me.lookupReference('searchBatchStatusCmb').getValue();
		var clientUser = Helper.isClientUser() ? 1 : 0;

		var batchStore = me.getStore('batchesList');
		var projectLocationStore = me.getStore('projectLocationComboList');
		var workZoneStore = me.getStore('workZoneComboList');
		var clientProdJobNumberStore = me.getStore('clientProdJobNumberComboList');
		var workLocationStore = me.getStore('workLocationComboList');

		// to load Batches
		if (projectCmb.getValue()) {
			batchStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : projectCmb.getValue(),
				'batchStatus' : searchBatchStatus,
				'clientUser' : clientUser
			});
			batchStore.load();
		}

		// to load project location combo
		if (projectCmb.getValue()) {
			projectLocationStore.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 :0
			});
			projectLocationStore.load();
			projectLocationStore.load(function(records, operation, success) {
				if (success) {
					if (projectLocationStore.getCount() == 1) {
						me.lookupReference('locationCmb').setValue(projectLocationStore.first().data.projectLocationId);
						me.lookupReference('locationCmbExternal').setValue(projectLocationStore.first().data.projectLocationId);
					}
				}
			});

			//Batch shoot date level work location combo load
			workLocationStore.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'isExternalUser' : (Helper.isClientUser() || Helper.isExternalUser()) ? 1 : 0
			});
			workLocationStore.load();
		}

		if (clientCmb.getValue()) {
			clientProdJobNumberStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			clientProdJobNumberStore.load();
		}

		workZoneStore.getProxy().setExtraParams({
			'contractType' : clientType,
			'unionLocalId' : 0
		});
		workZoneStore.load();

		if (!Permission.getIsMasterAdmin()) {
			me.lookupReference('isDoNotDisplayChecks').hide();
			me.lookupReference('eCAD').hide();
		}
		/*not required to populate default current time CPY-2059
		if (isExternalUser != null && isExternalUser == 0){
			me.lookupReference('txtArrivalTime').setValue(Ext.Date.format((Ext.Date.add(new Date(), Ext.Date.DAY, 0)), 'H:i'));
		}*/

		var reportGroupStore =  me.getStore('reportGroupComboList')
		reportGroupStore.getProxy();
		reportGroupStore.load();

		isExternalUser == 1 ? me.lookupReference('batchesDefaultBtn').hide(): me.lookupReference('batchesDefaultBtn').disable();
		me.getIsStandardTimeData(projectCmb.getValue());
		me.isLineProducerAndMpApproved(projectCmb.getValue(), 0, 0, false);
		me.loadProjectSpecialRule(null, projectCmb.getValue());

	},

	onBatchStatusSelect : function() {
		var me = this;
		me.resetFormData(false);
		me.loadBatchList();
	},

	showAllProjectBatchClick : function(field, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('projectNameColumn').show();
		} else {
			me.lookupReference('projectNameColumn').hide();
		}
		me.resetFormData(false);
		me.loadBatchList();
	},

	resetFormData : function(isClear) {
		var me = this;
		me.resetFormFields(me.lookupReference('batchesForm'));
		me.lookupReference('batchDefaultListGrid').getStore().removeAll();
		me.lookupReference('shootDaysCmb').reset();
		me.lookupReference('isDoNotDisplayChecks').enable();
		me.lookupReference('eCAD').enable();

		//me.lookupReference('txtDueDate').setDisabled(true);
		me.lookupReference('txtcheckPrintDate').enable();
		me.lookupReference('txtClientRequstedCheckDate').enable();
		if (isClear == true) {
			me.enableOrDisableButtons(false, true, true, true, true, true, true);
		}
		me.setShootDateField();
		me.loadProjectSpecialRule(null,Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue());
		me.setFieldValues();
	},

	loadBatchList : function() {
		var me = this;
		//me.resetFormFields(me.lookupReference('batchesForm'));
		me.lookupReference('batchDefaultListGrid').getStore().removeAll();
		me.setShootDateField();
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var searchBatchStatus = me.lookupReference('searchBatchStatusCmb').getValue();
		var clientUser = Helper.isClientUser() ? 1 : 0;
		searchBatchStatus = searchBatchStatus == "*" ? "All" : searchBatchStatus;
		var batchStore = me.getStore('batchesList');

		// to load Batches
		if (me.lookupReference('showBatchesCb').getValue() == true) {
			me.enableOrDisableButtons(true, true, true, true, true, true, true);

			batchStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : null,
				'batchStatus' : searchBatchStatus,
				'clientUser' : clientUser
			});
			batchStore.load();
		} else {
			me.enableOrDisableButtons(false, true, true, true, true, true, true);
			batchStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : projectCmb.getValue(),
				'batchStatus' : searchBatchStatus,
				'clientUser' : clientUser
			});
			batchStore.load();
		}
	},

	enableOrDisableButtons : function(saveBtn, deleteBtn, notesBtn, workBatchBtn, copyTCBtn, copyProjBtn, uploadFMSBtn) {
		var me = this;
		var onSave = me.lookupReference('tbSaveBtn');
		var onDelete = me.lookupReference('tbDeleteBtn');
		var onNote = me.lookupReference('tbNotesBtn');
		var onWorkBatch = me.lookupReference('tbWorkBatchBtn');
		var onCopyTC = me.lookupReference('tbCopyTimeCardsBtn');
		var onCopyProject = me.lookupReference('tbCopyToDiffProjectsBtn');
		var onUploadFMS = me.lookupReference('tbUploadToFMSBtn');

		if (saveBtn) {
			onSave.setDisabled(true);
		} else {
			onSave.setDisabled(false);
		}

		if (deleteBtn) {
			onDelete.setDisabled(true);
		} else {
			onDelete.setDisabled(false);
		}

		if (notesBtn) {
			onNote.setDisabled(true);
		} else {
			onNote.setDisabled(false);
		}

		if (workBatchBtn) {
			onWorkBatch.setDisabled(true);
		} else {
			onWorkBatch.setDisabled(false);
		}

		var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];

		if (copyTCBtn) {
			onCopyTC.setDisabled(true);
		} else {
			if ((headerBatchCombo.getValue() > 0) && (me.lookupReference('batchNumber').getValue() > 0) && (headerBatchCombo.getValue() != me.lookupReference('batchNumber').getValue())) {
				onCopyTC.setDisabled(false);
			} else {
				onCopyTC.setDisabled(true);
			}
		}

		if (copyProjBtn) {
			onCopyProject.setDisabled(true);
		} else {
			if (!Helper.isClientUser()) {
				onCopyProject.setDisabled(false);
			} else {
				onCopyProject.setDisabled(true);
			}
		}
		if(Helper.isClientUser()){
			me.lookupReference('tbUploadToFMSBtn').hide();
		}

		if (uploadFMSBtn) {
			onUploadFMS.setDisabled(true);
		} else {
			onUploadFMS.setDisabled(false);
		}
	},

	setForVenue : function() {
		var me = this;
		me.lookupReference('shootDateCol').setText('Date');
		// me.lookupReference('shootDatefield').setDisabled(true);
		me.lookupReference('workZoneCol').hide();
		me.lookupReference('crewCallTimeCol').hide();
		me.lookupReference('isNdbFlagCol').hide();
		me.lookupReference('isWalkingMealCol').hide();
		me.lookupReference('isGraceMeal1Col').hide();
		me.lookupReference('isGraceMeal2Col').hide();
		me.lookupReference('isGraceWrapCol').hide();

		me.lookupReference('timeInCol').show();
		me.lookupReference('timeM1OutCol').show();
		me.lookupReference('timeM1InCol').show();
		me.lookupReference('timeOutCol').show();

		var trackingKeyRecord = Helper.getCurrentProjectData();
		var tk1ValueCol = me.lookupReference('tk1ValueCol');
		var tk2ValueCol = me.lookupReference('tk2ValueCol');
		var tk3ValueCol = me.lookupReference('tk3ValueCol');
		var tk4ValueCol = me.lookupReference('tk4ValueCol');
		var tk5ValueCol = me.lookupReference('tk5ValueCol');
		var tk6ValueCol = me.lookupReference('tk6ValueCol');
		var tk7ValueCol = me.lookupReference('tk7ValueCol');
		var tk8ValueCol = me.lookupReference('tk8ValueCol');
		var tk9ValueCol = me.lookupReference('tk9ValueCol');
		var tk10ValueCol = me.lookupReference('tk10ValueCol');

		if (trackingKeyRecord.tk1Allow == 1 && tk1ValueCol) {
			tk1ValueCol.show();
			if ((trackingKeyRecord != null) && (trackingKeyRecord.tk1Name != null)) {
				tk1ValueCol.setText(trackingKeyRecord.tk1Name);
			}
		}
		if (trackingKeyRecord.tk2Allow == 1 && tk2ValueCol) {
			tk2ValueCol.show();
			if ((trackingKeyRecord != null) && (trackingKeyRecord.tk2Name != null)) {
				tk2ValueCol.setText(trackingKeyRecord.tk2Name);
			}
		}
		if (trackingKeyRecord.tk3Allow == 1 && tk3ValueCol) {
			tk3ValueCol.show();
			if ((trackingKeyRecord != null) && (trackingKeyRecord.tk3Name != null)) {
				tk3ValueCol.setText(trackingKeyRecord.tk3Name);
			}
		}
		if (trackingKeyRecord.tk4Allow == 1 && tk4ValueCol) {
			tk4ValueCol.show();
			if ((trackingKeyRecord != null) && (trackingKeyRecord.tk4Name != null)) {
				tk4ValueCol.setText(trackingKeyRecord.tk4Name);
			}
		}
		if (trackingKeyRecord.tk5Allow == 1 && tk5ValueCol) {
			tk5ValueCol.show();
			if ((trackingKeyRecord != null) && (trackingKeyRecord.tk5Name != null)) {
				tk5ValueCol.setText(trackingKeyRecord.tk5Name);
			}
		}
		if (trackingKeyRecord.tk6Allow == 1 && tk6ValueCol) {
			tk6ValueCol.show();
			if ((trackingKeyRecord != null) && (trackingKeyRecord.tk6Name != null)) {
				tk6ValueCol.setText(trackingKeyRecord.tk6Name);
			}
		}
		if (trackingKeyRecord.tk7Allow == 1 && tk7ValueCol) {
			tk7ValueCol.show();
			if ((trackingKeyRecord != null) && (trackingKeyRecord.tk7Name != null)) {
				tk7ValueCol.setText(trackingKeyRecord.tk7Name);
			}
		}
		if (trackingKeyRecord.tk8Allow == 1 && tk8ValueCol) {
			tk8ValueCol.show();
			if ((trackingKeyRecord != null) && (trackingKeyRecord.tk8Name != null)) {
				tk8ValueCol.setText(trackingKeyRecord.tk8Name);
			}
		}
		if (trackingKeyRecord.tk9Allow == 1 && tk9ValueCol) {
			tk9ValueCol.show();
			if ((trackingKeyRecord != null) && (trackingKeyRecord.tk9Name != null)) {
				tk9ValueCol.setText(trackingKeyRecord.tk9Name);
			}
		}
		if (trackingKeyRecord.tk10Allow == 1 && tk10ValueCol) {
			tk10ValueCol.show();
			if ((trackingKeyRecord != null) && (trackingKeyRecord.tk10Name != null)) {
				tk10ValueCol.setText(trackingKeyRecord.tk10Name);
			}
		}
	},

	setShootDateField : function() {
		var me = this;
		if (Helper.isCommercialClient()) {
			me.lookupReference('shootDaysCmb').show();
			me.lookupReference('displayShootDays').hide();
			me.lookupReference('payPremiumOvertimeCb').show();
			me.lookupReference('dspNote').show();
			me.lookupReference('shootDaysGrid').show();
		} else {
			me.lookupReference('shootDaysCmb').hide();
			me.lookupReference('displayShootDays').show();
			me.lookupReference('payPremiumOvertimeCb').hide();
			me.lookupReference('dspNote').hide();
			if (Helper.isVenueClient()) {
				me.lookupReference('shootDaysGrid').show();
			} else {
				me.lookupReference('shootDaysGrid').hide();
			}
		}
	},

	onShootDaysSelect : function() {
		var me = this;
		// me.isValidWorkStartDate();
		var workStartDate = me.lookupReference('txtWorkStartDate');
		if (workStartDate.getRawValue().length < 10) {
			Helper.showMessage('Error', 'You must enter a start date for the batch before adding shoot days', null, Ext.MessageBox.ERROR);
			workStartDate.focus();
			return false;
		} else {
			var shootDays = me.lookupReference('shootDaysCmb').getValue();
			me.setDefaultGrid(shootDays);
		}
	},

	setWorkStartDateLimit : function() {
		var me = this;
		var txtWorkStartDate = me.lookupReference('txtWorkStartDate');
		txtWorkStartDate.setVisible(false);
		if ((Helper.getCurrentClientData() != null) && ((Helper.getCurrentClientData().timeCardSow == 'SUNONLY') || (Helper.getCurrentClientData().timeCardSow == 'MONONLY'))) {
			var allowDay = 0;
			if (Helper.getCurrentClientData().timeCardSow == 'MONONLY') {
				allowDay = 1;
			}

			var disabledDays = [6];
			var c = 0;
			for (var d = 0; d <= 6; d++ ) {
				if (d != allowDay) {
					disabledDays[c] = d;
					c++;
				}
			}

			txtWorkStartDate.setDisabledDays(disabledDays);
			// me.lookupReference('txtWorkStartDate').setDisabledDaysText("The work-week must start on a Sunday");
		} else {
			txtWorkStartDate.setDisabledDays();
			if (Helper.getCurrentClientData().timeCardSow == 'SUNPRIOR') {
				// me.lookupReference('txtWorkStartDate').setDisabledDaysText("The work-week will start on the Sunday prior to the day you choose");
			} else {
				// me.lookupReference('txtWorkStartDate').setDisabledDaysText("The work-week may start on any day");
			}
		}
		txtWorkStartDate.setVisible(true);
	},

	onDisplaychecks : function(checkbox, newValue, oldValue){

		var me = this;

		var batchId = me.lookupReference('batchNumber').getValue();
		var batchStatus = me.lookupReference('batchStatus').getValue();

		if (newValue) {
			if (batchStatus != 'Sent to GL'){
				me.lookupReference('eCAD').reset();
				me.lookupReference('eCAD').setDisabled(true);
			} else {
				me.lookupReference('eCAD').setDisabled(false);
			}
		} else {
			me.lookupReference('eCAD').setDisabled(false);
		}
	},

	onWorkStartDateChange : function(field, newValue, oldValue) {
		var me = this;
		var txtWorkStartDate = me.lookupReference('txtWorkStartDate');
		if (Helper.isVenueClient()) {
			me.setDefaultGrid(7);
		}
		var maxDate = new Date();
		var minDate = new Date();
		if (txtWorkStartDate.getRawValue().length == 10) {
			var workStartDate = new Date(txtWorkStartDate.getValue());
			minDate.setDate(minDate.getDate() - 180);
			maxDate.setDate(maxDate.getDate() + 180);
			if (workStartDate > maxDate || workStartDate < minDate) {
				Helper.showMessage('Warning', 'Work Start Date is 6 months before/after the current date. Please verify.', null, Ext.MessageBox.INFO);
				txtWorkStartDate.focus();
			}
		}
	},

	setDefaultGrid : function(shootDays) {
		var me = this;
		var batchDefaultListGrid = me.lookupReference('batchDefaultListGrid');
		if (Helper.isVenueClient()) {
			batchDefaultListGrid.getStore().removeAll();
		}

		var store = batchDefaultListGrid.getStore();
		var gridRows = store.getCount();
		var newRows = shootDays - gridRows;

		var newRec = null;
		var tempDate = new Date();
		// Date d = new Date();
		var workStartDate = new Date(me.lookupReference('txtWorkStartDate').getValue());
		if (gridRows == 0) {
			tempDate = Ext.util.Format.date(workStartDate, 'm-d-Y');
			tempDate = new Date((workStartDate.getTime() - (24 * 3600000))); // back one day so that first row is correct
		} else {
			newRec = store.getAt(gridRows - 1); // get last record in grid
			tempDate = new Date(newRec.data.shootDate.substring(0, 10));
		}
		if (tempDate == null) {
			tempDate = Ext.util.Format.date(new Date('01/01/2009'), 'm-d-Y');
		}
		tempDate = new Date(tempDate.getTime() + (4 * 3600000)); // add 4 hours to deal with time of day issues

		if (newRows > 0) {
			for (var i = 0; i < newRows; i++ ) {
				tempDate = new Date(tempDate.getTime() + (24 * 3600000)); // add a day for each row

				if (Helper.isVenueClient()) {
					var shootDateFormat = Ext.util.Format.date(tempDate, 'm/d/Y - D');
					if ((i) <= newRows) {
						var newBatchDefault = Ext.create('CapsPay.model.project.BatchDefault', {
							// batchDefaultId : 0
						});
						this.isNewRecord = true;
						this.newRecordId = newBatchDefault.get('batchDefaultId');

						newBatchDefault.data.batchDefaultId = 0;
						newBatchDefault.data.shootDate = shootDateFormat;
						store.insert(store.getCount(), newBatchDefault);
					}
				} else {
					var rowEditing = batchDefaultListGrid.getPlugin('rowediting');
					rowEditing.cancelEdit();
					// Create a model instance
					var newBatchDefault = Ext.create('CapsPay.model.project.BatchDefault', {
						// batchDefaultId : 0
					});
					this.isNewRecord = true;
					this.newRecordId = newBatchDefault.get('batchDefaultId');

					newBatchDefault.data.batchDefaultId = 0;
					store.insert(store.getCount(), newBatchDefault);

					// rowEditing.startEdit(0, 0);
				}
			}
		} else {
			for (var i = gridRows - 1; i >= shootDays; i-- ) {
				newRec = store.getAt(i);
				store.remove(newRec);
			}
		}
	},
	workLocationRenderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
		var me = this;
		var workLocationList = me.getStore('workLocationComboList');
		var workIndex = workLocationList.findExact('projectLocationId', value);
		if (workIndex >= 0) {
			return workLocationList.getAt(workIndex).get('locationCode');
		}
		return "";
	},


	onUseFrenchHoursChecked : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('txtFrenchHoursDay1').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay2').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay3').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay4').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay5').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay6').setDisabled(false);
			me.lookupReference('txtFrenchHoursDay7').setDisabled(false);
		} else {
			me.lookupReference('txtFrenchHoursDay1').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay2').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay3').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay4').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay5').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay6').setDisabled(true);
			me.lookupReference('txtFrenchHoursDay7').setDisabled(true);
		}
	},

	setFieldValues : function() {
		var me = this;
		var isExternalUser = (Helper.isClientUser() || Helper.isExternalUser()) ? 1 :0;
		if ((Helper.getCurrentProjectData().projectId > 0) && (Helper.getCurrentProjectData() != null)) {
			if (!Helper.isClientUser() && (!Helper.isCommercialClient()) && (Helper.getCurrentProjectData().defaultWorkZone != null)) {
				me.lookupReference('defaultWorkZoneCmb').setValue(Helper.getCurrentProjectData().defaultWorkZone);
			}

			if (Helper.isCommercialClient()) {
				me.lookupReference('isWaiveMpCb').setValue(0);
			} else {
				if (Helper.getCurrentProjectData().isWaiveMP != null) {
					me.lookupReference('isWaiveMpCb').setValue(Helper.getCurrentProjectData().isWaiveMP);
				}
			}

			var isIgnorePremiumOTCbField = me.lookupReference('isIgnorePremiumOTCb');
			if ((Helper.getCurrentClientData().ignorePremiumOt == 1) || (Helper.getCurrentProjectData().isIgnorePremiumOT == 1)) {
				isIgnorePremiumOTCbField.setValue(true);
				isIgnorePremiumOTCbField.setDisabled(true);
			} else {
				isIgnorePremiumOTCbField.setValue(false);
				if (!Helper.isClientUser()) {
					isIgnorePremiumOTCbField.setDisabled(false);
				}
			}

			var isIgnorePremiumOTCb = isIgnorePremiumOTCbField.getValue() ? 1 : 0;

			if (("COMMERCIAL" == Helper.getCurrentClientData().clientType.toUpperCase()) && (isIgnorePremiumOTCb != null) && (isIgnorePremiumOTCb == 0)) {
				me.lookupReference('payPremiumOvertimeCb').show();
				me.lookupReference('dspNote').show();
			} else {
				me.lookupReference('payPremiumOvertimeCb').hide();
				me.lookupReference('dspNote').hide();
			}

			me.lookupReference('isAllowWalkingMealsCb').setValue(Helper.getCurrentProjectData().isAllowWalkingMeals);
			me.lookupReference('isUseFrenchHoursCb').setValue(Helper.getCurrentProjectData().isUseFrenchHours);
			me.lookupReference('locationCmb').setValue(Helper.getCurrentProjectData().projectLocationId);
			me.lookupReference('locationCmbExternal').setValue(Helper.getCurrentProjectData().projectLocationId);
			me.lookupReference('projectSpecialRuleIdCmb').setValue(Helper.getCurrentProjectData().projectSpecialRuleId);
			me.lookupReference('isTravelAtOTPremRateCb').setValue(Helper.getCurrentProjectData().isTravelAtOTpremiumRate);
			me.lookupReference('isDefaultOnProdCb').setValue(Helper.getCurrentProjectData().isDefaulOnProd);
			me.setDefaultCPJN(Helper.getCurrentProjectData().clientProductionJobNumberId);
			me.lookupReference('txtSignatoryNumber').setValue(Helper.getCurrentProjectData().signatoryNumber);
			me.lookupReference('cbIsCfwtExempt').setValue(Helper.getCurrentProjectData().isCFWTExempt);
		}
		me.lookupReference('BatchTypeCmb').enable();
		me.lookupReference('isDoNotDisplayChecks').enable();
		me.lookupReference('eCAD').enable();

		me.lookupReference('txtSubmittedDate').disable();
		me.lookupReference('txtArrivalDate').enable();
		me.lookupReference('txtArrivalTime').enable();
		me.lookupReference('payrollSourceCmb').enable();
		me.lookupReference('arrivalMethodCmb').enable();
		me.lookupReference('taxFrequencyCombo').enable();
		me.lookupReference('txtcheckPrintDate').enable();
		if ((Helper.getLoginData() != null) && (Helper.getLoginData().officeId > 0)) {
			me.lookupReference('processingOfficeCmb').setValue(Helper.getLoginData().officeId);
			me.lookupReference('officeInvoiceCmb').setValue(Helper.getLoginData().officeId);
		} else {
			me.setDefaultOffice();
		}
		if (!Helper.isClientUser()) {
			me.lookupReference('isInternalUseCb').setValue(1);
		}
		/* not required to populate default current time CPY-2059
		if (isExternalUser != null && isExternalUser == 0){
			me.lookupReference('txtArrivalTime').setValue(Ext.Date.format((Ext.Date.add(new Date(), Ext.Date.DAY, 0)), 'H:i'));
		}*/
		if(Helper.getCurrentProjectData().reportGroupId != null && Helper.getCurrentProjectData().reportGroupId > 0){
			me.lookupReference('reportGroupCmb').setValue(Helper.getCurrentProjectData().reportGroupId);
		}
		if (Helper.getCurrentClientData().isPaySheetPerTimecard != null && Helper.getCurrentProjectData().isPaySheetPerTimecard != null && Helper.getCurrentClientData().isPaySheetPerTimecard == 1 && Helper.getCurrentProjectData().isPaySheetPerTimecard == 1) {
			me.lookupReference('isPaySheetPerTimecard').setValue(true);
			me.lookupReference('isPaySheetPerTimecard').setDisabled(false);
		} else {
			me.lookupReference('isPaySheetPerTimecard').setValue(false);
			me.lookupReference('isPaySheetPerTimecard').setDisabled(true);
		}
		/*if (me.lookupReference('txtDueDate').getValue () != null) {
			me.lookupReference('txtDueDate').setDisabled(false);
		} else {
			me.lookupReference('txtDueDate').setDisabled(true);

		}*/

		me.getIsStandardTimeData(Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue());
		me.isLineProducerAndMpApproved(Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue(), 0, 0, false);
		me.afterPayrollSourceCmbRender();
	},

	setDefaultOffice : function() {
		// setting the Office COMBO default value
		var me = this;
		var officeList = me.getStore('officeComboList');
		var officeRecord = officeList.findRecord('processCenterName', 'LA');
		if (officeRecord != null) {
			me.lookupReference('processingOfficeCmb').setValue(officeRecord.get('officeId'));
		} else {
			me.lookupReference('processingOfficeCmb').setValue(1);
		}

		var officeByVirtualList = me.getStore('officeComboListByVirtual');
		var officeByVirtualRecord = officeByVirtualList.findRecord('processCenterName', 'LA');
		if (officeByVirtualRecord != null) {
			me.lookupReference('officeInvoiceCmb').setValue(officeByVirtualRecord.get('officeId'));
		} else {
			me.lookupReference('officeInvoiceCmb').setValue(1);
		}
	},

	setDefaultCPJN : function(CPJN) {
		var me = this;
		var cpjnStore = me.getStore('clientProdJobNumberComboList');
		var cpjnExists = cpjnStore.findExact('clientProductionJobNumberId', CPJN);
		if (cpjnExists >= 0) {
			me.lookupReference('clientProductionJobNumberCmb').setValue(CPJN);
		} else {
			me.lookupReference('clientProductionJobNumberCmb').setValue("");
		}
	},

	showInternalFields : function(show) {
		var me = this;
		me.lookupReference('formBatch2').setVisible(show);
		if (Helper.isCommercialClient()) {
			me.lookupReference('isWaiveMpCb').setVisible(false);
			me.lookupReference('isWaiveDisplayField').show();
		} else {
			me.lookupReference('isWaiveMpCb').setVisible(show);
			me.lookupReference('isWaiveDisplayField').hide();
		}
	},

	onGridEditorBeforeEdit : function(editor, ctx, eOpts) {
		var me = this;
		me.currentRowIndex = ctx.rowIdx;
		me.currentColIndex = ctx.colIdx;
		if (!Helper.isClientUser() && ctx.column.dataIndex == "projectLocationId") {
			return false;
		}
		if (Helper.isVenueClient() && ctx.column.dataIndex == "shootDate") {
			return false;
		} else {
			ctx.record.set('shootDate', Ext.util.Format.date(ctx.record.get('shootDate').substring(0,10), 'm/d/Y - D'));
		}
	},

	onGridEditorEdit : function(editor, ctx, eOpts) {
		var me = this;
		ctx.record.set('deleted', 0);
		if (!Helper.isVenueClient() && ctx.column.dataIndex == "shootDate") {
			ctx.record.set('shootDate', Ext.util.Format.date(ctx.record.get('shootDate'), 'm/d/Y - D'));
		}
		me.isNewRecord = false;
		me.newRecordId = null;
	},

	changeShootDateFormat : function(value) {
		return value ? Ext.util.Format.date(value, 'Y-m-d') : '';
	},

	onGridEditorCancelEdit : function(editor, ctx, eOpts) {
		var me = this;
		if (me.newRecordId && ctx.record.get('batchDefaultId') === me.newRecordId && me.isNewRecord) {
			ctx.grid.getStore().remove(ctx.record);
			me.isNewRecord = false;
			me.newRecordId = null;
		}
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the current form object

			Helper.showProgressWin('Loading...', 'Please wait...');
			var me = this;

			var isExternalUser = (Helper.isClientUser() || Helper.isExternalUser()) ? 1 :0;
			if(isExternalUser != 1){
				selectedRecord.data.batchStatus.toUpperCase() == 'OPEN' ? me.lookupReference('batchesDefaultBtn').enable() : me.lookupReference('batchesDefaultBtn').disable();
			}
			// store feeTypeId
			me.batchId = selectedRecord.get('batchId');

			me.currentForm = me.lookupReference('batchesForm');

			// load record in form

			me.currentForm.loadRecord(selectedRecord);
			var segBtn = Ext.ComponentQuery.query('segmentedbutton[reference=batchTimeFormatToggle]')[0];
			if (segBtn) {
				segBtn.setValue(selectedRecord.getData().isStandardTime);
				segBtn.items.each(function(item) {
					if (item.value == selectedRecord.getData().isStandardTime) {
						item.addCls('seg-btn-active');
						item.removeCls('seg-btn-inactive');
					} else {
						item.addCls('seg-btn-inactive');
						item.removeCls('seg-btn-active');
					}
				});
			}
			me.isLineProducerAndMpApproved(selectedRecord.getData().projectId, selectedRecord.getData().is111LineProducerOtApproved, selectedRecord.getData().is111MpApproved, true);
			/*var is111LineProducerOtApproved = me.lookupReference('is111LineProducerOtApproved');
			var is111MpApproved = me.lookupReference('is111MpApproved');
			if (selectedRecord.getData().is111LineProducerOtApproved == 1) {
				is111LineProducerOtApproved.show();
				is111LineProducerOtApproved.setValue(selectedRecord.getData().is111LineProducerOtApproved);
			} else {
				is111LineProducerOtApproved.hide();
			}
			if (selectedRecord.getData().is111MpApproved == 1) {
				is111MpApproved.show();
				is111MpApproved.setValue(selectedRecord.getData().is111MpApproved);
			} else {
				is111MpApproved.hide();
			}*/
			if (isExternalUser == 0){
				me.lookupReference('locationCmb').setValue(selectedRecord.getData().projectLocationId);
			}

			if(selectedRecord.getData().arrivalTime) {
				var txtArrivalTime = me.lookupReference('txtArrivalTime');
				txtArrivalTime.suspendEvents();
				me.lookupReference('txtArrivalTime').setValue(selectedRecord.getData().arrivalTime);
				txtArrivalTime.resumeEvents();
			}
			if(selectedRecord.getData().arrivalDate) {
				var txtArrivalDate = me.lookupReference('txtArrivalDate');
				txtArrivalDate.suspendEvents();
				me.lookupReference('txtArrivalDate').setValue(Ext.Date.parse(selectedRecord.getData().arrivalDate, "Y-m-d H:i:s"));
				txtArrivalDate.resumeEvents();
			}
			if (selectedRecord.get('batchStatus') != null && selectedRecord.get('batchStatus') != 'Open') {
				me.lookupReference('BatchTypeCmb').disable();
				me.lookupReference('payrollSourceCmb').disable();
				me.lookupReference('arrivalMethodCmb').disable();
			} else {
				me.lookupReference('BatchTypeCmb').enable();
				me.lookupReference('payrollSourceCmb').enable();
				me.lookupReference('arrivalMethodCmb').enable();
			}
			if (selectedRecord.get('batchStatus') == 'Completed' ||
				selectedRecord.get('batchStatus') == 'Submitted' ||
				selectedRecord.get('batchStatus') == 'InReview' ||
				selectedRecord.get('batchStatus') == 'Submitted-ING' ||
				selectedRecord.get('batchStatus') == 'In Progress-ING' ||
				selectedRecord.get('batchStatus') == 'Error-ING' ||
				selectedRecord.get('batchStatus') == 'Completed-ING' ) {
				me.lookupReference('payrollSourceCmb').enable();
				me.lookupReference('arrivalMethodCmb').enable();
			}

			if ((!Ext.isEmpty(selectedRecord.get('batchStatus'))
					&& (selectedRecord.get('batchStatus') == 'Submitted' || selectedRecord.get('batchStatus') == 'InReview' || selectedRecord.get('batchStatus') == 'Rejected'))
				&& (Ext.isEmpty(selectedRecord.get('payrollSourceId')) || selectedRecord.get('payrollSourceId') == 0)
				&& (!Ext.isEmpty(selectedRecord.get('source')) && selectedRecord.get('source') == 'ETC')) {
				me.lookupReference('payrollSourceCmb').setValue(6);
			}

            if (selectedRecord.get('isEtcBatch') == 1 && selectedRecord.get('source') == 'ETC'
                && (selectedRecord.get('arrivalMethodId') == null || selectedRecord.get('arrivalMethodId') == 0) ) {
                me.lookupReference('arrivalMethodCmb').setValue(11);
            }

			if (selectedRecord.get('notes') > 0) {
				me.lookupReference('txtNoteMessage').setText('** Notes have been entered');
			} else {
				me.lookupReference('txtNoteMessage').setText('');
			}

			if (selectedRecord.get('batchStatus') == 'Sent to GL' || selectedRecord.get('isErrored') == 1) {
				me.lookupReference('isDoNotDisplayChecks').disable();
				me.lookupReference('eCAD').disable();
			} else {
				me.lookupReference('isDoNotDisplayChecks').enable();
				if (selectedRecord.get('isDoNotDisplayChecks')==1){
					me.lookupReference('eCAD').disable();
				}
				else {
					me.lookupReference('eCAD').enable();
				}
			}

			if (selectedRecord.get('batchStatus') != 'Sent to GL' && (selectedRecord.get('batchType') == 'Adjustment' || selectedRecord.get('batchType') == 'Reissue-Checks')) {
				me.lookupReference('txtSubmittedDate').enable();
			} else {
				me.lookupReference('txtSubmittedDate').disable();
			}
		
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			Ext.MessageBox.hide();
			if (me.lookupReference('showBatchesCb').getValue() == true) {
				me.enableOrDisableButtons(true, true, true, true, true, true, true);
			} else {
				me.enableOrDisableButtons(false, false, false, false, false, false, false);
			}
			if(isExternalUser == 1 && selectedRecord.get('batchStatus') == 'Submitted'){
				me.enableOrDisableButtons(true, true, false, false, false, true, true);
			}
			if (Helper.isClientUser()) {
				me.lookupReference('tbDeleteBtn').hide();
				me.lookupReference('tbCopyToDiffProjectsBtn').hide();
			}
			me.lookupReference('shootDaysCmb').clearValue();
			var batchDefaultStore = me.getStore('batchDefaultListStore');
			batchDefaultStore.getProxy().setExtraParams({
				batchId : selectedRecord.get('batchId')
			});
			batchDefaultStore.load(function(records, operation, success) {
				if (success) {
					if (records.length > 0) {
						var shootDays = batchDefaultStore.getCount();
						me.lookupReference('shootDaysCmb').setValue(shootDays);
					}
				}
			if(selectedRecord.get('batchStatus').toLowerCase().includes('sent to gl') || selectedRecord.get('batchStatus').toLowerCase().includes('invoiced-cp')){
				me.lookupReference('txtcheckPrintDate').setDisabled(true);
				me.lookupReference('txtClientRequstedCheckDate').setDisabled(true);
			}
			else{
				me.lookupReference('txtcheckPrintDate').enable();
				me.lookupReference('txtClientRequstedCheckDate').enable();
				}
			});

			if(selectedRecord.data.invoiceNum ===0){
				me.lookupReference('invoiceNum').setValue(null);
			}
			if (me.lookupReference('payrollSourceCmb').getValue() != null) {
				me.lookupReference('payrollSourceCmb').disable();
			} else {
				me.lookupReference('payrollSourceCmb').enable();
			}
			if (me.lookupReference('arrivalMethodCmb').getValue() != null) {
				if (selectedRecord.get('source') != 'CapsPay' || selectedRecord.get('payrollSourceId') == 1 || selectedRecord.get('batchType') == 'Adjustment') {
					me.lookupReference('arrivalMethodCmb').disable();
				}
			} else {
				me.lookupReference('arrivalMethodCmb').enable();
			}

			/*if (me.lookupReference('txtDueDate').getValue () != null) {
				me.lookupReference('txtDueDate').setDisabled(false);
			} else {
				me.lookupReference('txtDueDate').setDisabled(true);
			}*/
		}
	},

	onClearBtnClick : function(isCloseTimecardScreen) {
		var me = this;
		me.resetFormData(true);
		me.lookupReference('batchesDefaultBtn').disable();
		if (isCloseTimecardScreen) {
			var timecardView = Ext.ComponentQuery.query('batch-timecard')[0];
			if (timecardView != null && timecardView != undefined)
				timecardView.destroy();
		}
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		me.refreshGrid();
	},

	refreshGrid : function() {
		var me = this;
		me.reloadGrid(me.lookupReference('batchesGrid'), me.lookupReference('batchesForm'));
		me.enableOrDisableButtons(false, true, true, true, true, true, true);
		me.lookupReference('locationCmb').getStore().load();
		me.lookupReference('locationCmbExternal').getStore().load();
		me.lookupReference('processingOfficeCmb').getStore().load();
		me.lookupReference('officeInvoiceCmb').getStore().load();
		me.loadProjectSpecialRule(null,Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue());
		me.lookupReference('defaultWorkZoneCmb').getStore().load();
		me.lookupReference('clientProductionJobNumberCmb').getStore().load();
		me.getStore('workLocationComboList').load();
		me.lookupReference('batchDefaultListGrid').getStore().removeAll();
		(Helper.isExternalUser() || Helper.isClientUser()) ? me.lookupReference('batchesDefaultBtn').hide() : me.lookupReference('batchesDefaultBtn').disable();
		me.setFieldValues();
	},

	onSaveBtnClick : function() {
		var me = this;
		me.currentForm = me.lookupReference('batchesForm');
		me.currentGrid = me.lookupReference('batchesGrid');
		var formFieldValues = me.prepareRequestObject();
		var selectedRecord = me.currentGrid.getSelection()[0];
		var isExternalUser = (Helper.isClientUser() || Helper.isExternalUser()) ? 1 :0;

		if (formFieldValues.batchId && selectedRecord != null && selectedRecord != undefined) {
			formFieldValues.isEtcBatch = selectedRecord.getData().isEtcBatch;
			formFieldValues.source = selectedRecord.getData().source;
            formFieldValues.estimatedGross = selectedRecord.data.estimatedGross;
            formFieldValues.expectedTimecardCount = selectedRecord.data.expectedTimecardCount;
		}
		if (me.isUpdateCheckPrintDateChanged && formFieldValues.batchId != null && formFieldValues.batchId != '') {
			var checkPrintDate = me.lookupReference('txtcheckPrintDate').getRawValue();
			me.updateCheckPrintDateForInvoices(formFieldValues.batchId, checkPrintDate)
		}
		if (me.isUpdateTimecardsTaxFrequency && formFieldValues.batchId != null && formFieldValues.batchId != '') {
			var taxFrequencyCombo = me.lookupReference('taxFrequencyCombo');
			Ext.Msg.show({
				title : 'Info',
				msg :  'Do you want to update all existing timecards that have not been Invoiced?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				modal: true,
				fn : function(btn) {
					if (btn == 'yes') {
						me.updateTaxFrequenciesForTimecards(taxFrequencyCombo.getValue());
						formFieldValues.updateTaxFrequenciesForTimecards = 1;
						// Mixin - function to save the form
						me.onSaveFormDetails(me.currentGrid, me.currentForm, formFieldValues, isExternalUser);
					} else {
						formFieldValues.updateTaxFrequenciesForTimecards = 0;
						// Mixin - function to save the form
						me.onSaveFormDetails(me.currentGrid, me.currentForm, formFieldValues, isExternalUser);
					}
				}
			});
		} else {
			me.onSaveFormDetails(me.currentGrid, me.currentForm, formFieldValues, isExternalUser);
		}
	},

	onSaveFormDetails : function (currentGrid, currentForm, formFieldValues, isExternalUser) {
		var me = this;
		if (currentForm.isValid() && me.isBatchValid()) {
			if (formFieldValues.batchId != null && formFieldValues.batchId != '') { // update the record
				me.saveFormDetails(currentGrid, currentForm, formFieldValues, true, true, false);
			} else { // new record saving
				if(isExternalUser == 1){
					Ext.Msg.show({
						title : 'Info',
						msg :  'Please click submit to CAPS once you are completed with the timecard entries. In order for CAPS to begin the review process of this payroll you MUST provide the original timecards to CAPS and notify your CAPS Coordinator',
						buttons : Ext.Msg.OK,
						icon : Ext.Msg.INFO,
						fn : function(btn) {
							if (btn === 'ok') {
								me.saveFormDetails(currentGrid, currentForm, formFieldValues, false, false, true);
							} else {
								return;
							}
						}
					});
				} else {
					me.saveFormDetails(currentGrid, currentForm, formFieldValues, false, false, true);
				}
			}
		}
	},

	// common function to save/update the form
	saveFormDetails : function(currentGrid, currentForm, formFieldValues, isUpdate, isGridListRefresh, isNew) {
		var me = this;
		formFieldValues.deleted = 0;
		if (!currentForm.isValid()) {
			return;
		}
		if (isUpdate) {
			// Showing the progress bar
			me.showProgressWindow('Updating, please wait...', 'Updating...');
		} else {
			if(Ext.isEmpty(formFieldValues.source)){
				var isExternalUser = (Helper.isClientUser() || Helper.isExternalUser()) ? 1 :0;
				if(isExternalUser == 1){
					formFieldValues.source = 'CapsPayEXT';
				} else {
					formFieldValues.source = 'CapsPay';
				}
			}
			// Showing the progress bar
			me.showProgressWindow('Saving, please wait...', 'Saving...');
		}
		// code to save record(create/update operation)
		me.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues, isGridListRefresh, isNew);
	},

	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh, isNew) {
		// add login user id
		formValues.createdUser = Helper.getLoginUserId();
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000,
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if(record.message != null){
						Helper.showMessage('Error', record.message, null, Ext.MessageBox.ERROR);
						return;
					}
					if (record != undefined) {
						// me.showPageSpecificMessageBasedUponUpdateCount(record);
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								if (isGridListRefresh == null || !isGridListRefresh) {
									var modelObj = Ext.create(currentGrid.modelName);
									// copy all record data to model object
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									me.reloadGrid(currentGrid, currentForm);
									// call here to update the current client detail information
									var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
									var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
									if (isNew) {
										localStorage.setItem('batchId', 0);
										headerController.getUpdatedBatchComboList(headerProjectCombo.getValue(), null, null);
									} else if (record.deleted = 1) {
										headerController.getUpdatedBatchComboList(headerProjectCombo.getValue(), null, null);
										Helper.removeDependentTabItem('isBatchHeaderDependent');
									}
								} else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
									var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
									var headerController = Ext.ComponentQuery.query('app-header')[0].getController();

									if (headerBatchCombo.getSelectedRecord() != undefined) {
										if (headerBatchCombo.getValue() == record.batchId) {
											headerController.getCurrentBatchDetail(record.batchId);
										}
									}
								}
								me.lookupReference('batchDefaultListGrid').getStore().removeAll();
								me.setShootDateField();
								me.setFieldValues();
								if (Helper.getCurrentClientData().isHasOutstandingBalance == 1 && !Helper.isClientUser()) {
									Helper.showMessage('', 'Client Has Outstanding Balance, Please Contact Supervisor.', null, Ext.MessageBox.ALTER);
								}
								//Refreshing worklist data
								var workListView = Ext.ComponentQuery.query('eor-worklist')[0];
								if (workListView != undefined) {
									var workListController = workListView.getController();
									if (workListController.getStore('workListDetails').getCount() > 0) {
										workListController.onRefreshBtnClick();
									}
								}
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	prepareRequestObject : function() {
		var me = this;
		var isExternalUser = (Helper.isClientUser() || Helper.isExternalUser()) ? 1 :0;
		var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var headerBatchCombo = Ext.ComponentQuery.query('#headerBatchComboItemId')[0];
		me.currentForm = me.lookupReference('batchesForm');
		me.currentGrid = me.lookupReference('batchesGrid');
		var arrivalTime = me.lookupReference('txtArrivalTime').getRawValue();
		var trailingZero = "0";
		//if (arrivalTime.indexOf(":") == 1 && arrivalTime != undefined) {
		//	arrivalTime = trailingZero.concat(arrivalTime);
		//}
		/*#14519 - Add Additional Batch Arrival Date & Time Validations - Ticket Changes*/
		if (arrivalTime != undefined && arrivalTime != null && arrivalTime != '') {
			var arrivalTimeHH = arrivalTime.split(":").shift();
			var arrivalTimeMM = arrivalTime.split(":").pop();
			if(arrivalTimeHH.length == 1){
				arrivalTimeHH = trailingZero.concat(arrivalTimeHH);
			}
			arrivalTimeHH = arrivalTimeHH.concat(":");
			if(arrivalTimeMM.length == 1){
				arrivalTimeMM = trailingZero.concat(arrivalTimeMM);
			}
			arrivalTime = arrivalTimeHH.concat(arrivalTimeMM);
		}

		var batchesForm1 = me.lookupReference('batchesForm1').getValues();
		var batchesForm2 = me.lookupReference('batchesForm2').getValues();
		var formValues = batchesForm2;
		formValues.batchType = me.lookupReference('BatchTypeCmb').getValue();
		if (me.lookupReference('isUseFrenchHoursCb').getValue() == 0) {
			formValues.frenchHoursDay1 = '';
			formValues.frenchHoursDay2 = '';
			formValues.frenchHoursDay3 = '';
			formValues.frenchHoursDay4 = '';
			formValues.frenchHoursDay5 = '';
			formValues.frenchHoursDay6 = '';
			formValues.frenchHoursDay7 = '';
		}
		formValues.batchId = me.lookupReference('batchNumber').getValue();
		formValues.updateCount = batchesForm1.updateCount;
		formValues.batchStatus = me.lookupReference('batchStatus').getValue();
		formValues.batchDescription = batchesForm1.batchDescription;
		formValues.workStartDate = batchesForm1.workStartDate;
		formValues.dueDate = me.lookupReference('txtDueDate').getValue();
		formValues.payDate = me.lookupReference('payDate').getValue();
		formValues.isAllowPremiumOT = batchesForm1.isAllowPremiumOT;
		formValues.submittedDate = me.lookupReference('txtSubmittedDate').getValue();
		formValues.arrivalDate = me.lookupReference('txtArrivalDate').getValue();
		formValues.payrollSourceId = me.lookupReference('payrollSourceCmb').getValue();
		formValues.arrivalMethodId = me.lookupReference('arrivalMethodCmb').getValue();
		formValues.isDoNotDisplayChecks = me.lookupReference('isDoNotDisplayChecks').getValue() == true ? 1 : 0;
		formValues.eCAD = batchesForm1.eCAD;
		formValues.liveChecksOnly = batchesForm1.liveChecksOnly;
		formValues.payrollInputId = me.lookupReference('payrollInputId').getValue();
		formValues.checkPrintDate = me.lookupReference('txtcheckPrintDate').getValue();
		formValues.is111LineProducerOtApproved = me.lookupReference('is111LineProducerOtApproved').getValue() ? 1 : 0;
		formValues.is111MpApproved = me.lookupReference('is111MpApproved').getValue() ? 1 : 0;
		if (isExternalUser != null && isExternalUser == 1 && (formValues.batchId == null || formValues.batchId == undefined)){
			formValues.arrivalTime = null;
		}
		else {
			formValues.arrivalTime = arrivalTime;
		}
		var locationCmb = (Helper.isClientUser() || Helper.isExternalUser()) ? me.lookupReference('locationCmbExternal') : me.lookupReference('locationCmb');
		if (locationCmb.getSelectedRecord() != undefined) {
			formValues.locationId = locationCmb.getSelectedRecord().get('locationId');
			formValues.projectLocationId = locationCmb.getSelectedRecord().get('projectLocationId');
		}
		formValues.projectId = headerProjectCombo.getValue();
		formValues.batchIdTo = headerBatchCombo.getValue();
		formValues.taxFrequency = me.lookupReference('taxFrequencyCombo').getValue();
		formValues.clientReqCheckPrintedDate = me.lookupReference('txtClientRequstedCheckDate').getValue();
		var toggle = this.lookupReference('batchTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];
		formValues.isStandardTime = activeVal;
		// formValues.clientId = Helper.getCurrentClientData().clientId;

		var batchDefaultGrid = me.lookupReference('batchDefaultListGrid');
		var batchDefaultStore = batchDefaultGrid.getStore();

		var batchDefaultDtoList = [];
		for (var i = 0; i < batchDefaultStore.data.items.length; i++ ) {
			var record = batchDefaultStore.data.items[i].getData();// batchDefaultStore.data.items[i];
			var sdate = me.changeShootDateFormat(record.shootDate.substring(0, 10));
			record.shootDate = sdate;
			record.isNdbFlag = record.isNdbFlag ? 1 : 0;
			record.isWalkingMeal = record.isWalkingMeal ? 1 : 0;
			record.isGraceMeal1 = record.isGraceMeal1 ? 1 : 0;
			record.isGraceMeal2 = record.isGraceMeal2 ? 1 : 0;
			record.isGraceWrap = record.isGraceWrap ? 1 : 0;
			record.updateDatetime = null;
			batchDefaultDtoList.push(record);
		}
		formValues.batchDefaultDtoList = batchDefaultDtoList;
		return formValues;
	},

	isBatchValid : function() {
		var me = this;
		var maxDate = new Date();
		var minDate = new Date();
		me.currentForm = me.lookupReference('batchesForm');
		var batchesForm1 = me.lookupReference('batchesForm1').getValues();
		var batchLocation = batchesForm1.projectLocationId;
		//var workStartDate = new Date(me.lookupReference('txtWorkStartDate').getValue());
		var arrivalTime = me.lookupReference('txtArrivalTime').getRawValue();
		var trailingZero = "0";
		if (arrivalTime.indexOf(":") == 1 && arrivalTime != undefined) {
			arrivalTime = trailingZero.concat(arrivalTime);
		}
		minDate.setDate(minDate.getDate() - 180);
		maxDate.setDate(maxDate.getDate() + 180);

		var batchStatus = Helper.getBatchStatusByBatchId(me.lookupReference('batchNumber').getValue());
		/*if (workStartDate > maxDate || workStartDate < minDate) {
			Helper.showMessage('Error', 'Work Start Date is 6 months before/after the current date. Please verify.', null, Ext.MessageBox.ERROR);
			me.lookupReference('txtWorkStartDate').focus();
			return false;
		}*/

		var txtDueDate = me.lookupReference('txtDueDate');
		var batchTypeCmb = me.lookupReference('BatchTypeCmb');
		var locationCmb = (Helper.isClientUser() || Helper.isExternalUser()) ? me.lookupReference('locationCmbExternal') : me.lookupReference('locationCmb');
		var processingOfficeCmb = me.lookupReference('processingOfficeCmb');
		var txtArrivalDate = me.lookupReference('txtArrivalDate');
		var payrollSourceCmb = me.lookupReference('payrollSourceCmb');
		var txtArrivalTime = me.lookupReference('txtArrivalTime');
		var arrivalMethodCmb;
		if (me.lookupReference('arrivalMethodCmb') != undefined || me.lookupReference('arrivalMethodCmb') != null) {
			arrivalMethodCmb = me.lookupReference('arrivalMethodCmb');
		}
		var clientReqCheckDate = me.lookupReference('txtClientRequstedCheckDate');
		var today = Ext.Date.clearTime(new Date());
		var timestamp = new Date(new Date());
		if (!Helper.isClientUser()) {
			/*if (txtDueDate.getRawValue().length < 10) {
				Helper.showMessage('Error', 'You must enter a due date for the batch as MM/DD/YYYY', null, Ext.MessageBox.ERROR);
				txtDueDate.focus();
				return false;
			}*/

			if (!Ext.isEmpty(txtArrivalDate.getRawValue()) && Ext.isEmpty(txtArrivalTime.getRawValue())){
				Helper.showMessage('Error', 'You must enter Arrival Time', null, Ext.MessageBox.ERROR);
				txtArrivalTime.focus();
				return false

			}else if(Ext.isEmpty(txtArrivalDate.getRawValue()) && !Ext.isEmpty(txtArrivalTime.getRawValue())) {
				Helper.showMessage('Error', 'You must enter Arrival Date', null, Ext.MessageBox.ERROR);
				txtArrivalDate.focus();
				return false;
			}else if (!Ext.isEmpty(txtArrivalDate.getRawValue()) && !Ext.isEmpty(txtArrivalTime.getRawValue())) {
				var isValid = /^([0-1]?[0-9]|2[0-3]):([0-5][0-9]|[0-9])$/.test(txtArrivalTime.getRawValue());

				if (!isValid) {
					Helper.showMessage('Error', 'Invalid arrival time. Please follow format HH:MM', null, Ext.MessageBox.ERROR);
					txtArrivalTime.focus();
					return false;
				}
				/*#14519 - Add Additional Batch Arrival Date & Time Validations - Ticket Changes*/
				var nowDate = new Date();
				var past = new Date(txtArrivalDate.getRawValue());
				var dayCount = 0;
				while (nowDate >= past) {
					dayCount++;
					past.setDate(past.getDate() + 1);
				}
				if (dayCount > 10) {
					Helper.showMessage('Error', 'Arrival Date cannot be more than 10 days prior of current date.', null, Ext.MessageBox.ERROR);
					txtArrivalDate.focus();
					return false;
				}
				if ((txtArrivalDate.getRawValue() > Ext.Date.format(timestamp, 'Y-m-d')) ||
					(txtArrivalDate.getRawValue() == Ext.Date.format(timestamp, 'Y-m-d') && arrivalTime > Ext.Date.format(timestamp, 'H:i'))) {
					Helper.showMessage('Error', 'The Arrival Date and Time entered cannot be future date and/or time', null, Ext.MessageBox.ERROR);
					txtArrivalDate.focus();
					return false;
				}
			}else if(batchStatus.toLowerCase() == 'invoiced'){
				Helper.showMessage('Error', 'The Arrival Date and Time can not be removed after Pre-Invoice.', null, Ext.MessageBox.ERROR);
				txtArrivalDate.focus();
				return false;
			}


			if (batchTypeCmb.getRawValue().length < 1) {
				Helper.showMessage('Error', 'You must select a batch-type', null, Ext.MessageBox.ERROR);
				batchTypeCmb.focus();
				return false;
			}
			if (locationCmb.getRawValue().length < 1) {
				Helper.showMessage('Error', 'You must select a default work-location for the batch', null, Ext.MessageBox.ERROR);
				locationCmb.focus();
				return false;
			}
			if (processingOfficeCmb.getRawValue().length < 1) {
				Helper.showMessage('Error', 'You must select a processing office for the batch', null, Ext.MessageBox.ERROR);
				processingOfficeCmb.focus();
				return false;
			}
			if (Ext.isEmpty(payrollSourceCmb.getValue())) {
				Helper.showMessage('Error', 'You must select a payroll source', null, Ext.MessageBox.ERROR);
				payrollSourceCmb.focus();
				return false;
			}
			if (arrivalMethodCmb != undefined || arrivalMethodCmb != null) {
				if (Ext.isEmpty(arrivalMethodCmb.getValue())) {
					Helper.showMessage('Error', 'You must select a Arrival Method', null, Ext.MessageBox.ERROR);
					arrivalMethodCmb.focus();
					return false;
				}
			}
		} else {
			if (batchLocation == null || batchLocation == ""){
				Helper.showMessage('Error', 'You must select a default work-location for the batch', null, Ext.MessageBox.ERROR);
				locationCmbExternal.focus();
				return false;
			}
		}

		if ((me.lookupReference('isUseFrenchHoursCb').getValue()) && (me.lookupReference('txtFrenchHoursDay1').getRawValue().length < 10) && (me.lookupReference('txtFrenchHoursDay2').getRawValue().length < 10) && (me.lookupReference('txtFrenchHoursDay3').getRawValue().length < 10)
			&& (me.lookupReference('txtFrenchHoursDay4').getRawValue().length < 10) && (me.lookupReference('txtFrenchHoursDay5').getRawValue().length < 10) && (me.lookupReference('txtFrenchHoursDay6').getRawValue().length < 10)
			&& (me.lookupReference('txtFrenchHoursDay7').getRawValue().length < 10)) {
			Helper.showMessage('Error', 'You must enter at least one French Day', null, Ext.MessageBox.ERROR);
			return false;
		}

		var store = me.lookupReference('batchDefaultListGrid').getStore();
		var gridRows = store.getCount();
		var rowEditing = me.lookupReference('batchDefaultListGrid').getPlugin('rowediting');
		// var newRows = shootDays - gridRows;
		var selRow = 0;
		if (gridRows > 0) {
			var i = 0;
			while (i < gridRows) {
				selRow = i;
				var record = store.getAt(i);
				if (store.getAt(i) != null) {
					if (!Helper.isVenueClient()) {
						if (record.data.shootDate == '') {
							Helper.showMessage('Error', 'You must select a Shoot Date for each shoot day', null, Ext.MessageBox.ERROR);
							rowEditing.startEdit(selRow, 4);
							return false;
						}
						if (record.data.workZone == '') {
							Helper.showMessage('Error', 'You must select a Work Zone for each shoot day', null, Ext.MessageBox.ERROR);
							rowEditing.startEdit(selRow, 5);
							return false;
						}
						if ((record.data.isNdbFlag == 1) && (parseFloat(record.data.crewCallTime) <= 0)) {
							Helper.showMessage('Error', 'You must enter a Crew Call Time if there is an NDB on a shoot day', null, Ext.MessageBox.ERROR);
							rowEditing.startEdit(selRow, 6);
							return false;
						}
					} else {

						var timeIn = parseFloat(record.data.timeIn);
						var timeM1Out = parseFloat(record.data.timeM1Out);
						var timeM1In = parseFloat(record.data.timeM1In);
						var timeOut = parseFloat(record.data.timeOut);
						if (((timeIn > timeM1Out) && (timeM1Out != 0.00)) || (timeM1Out > timeM1In) || (timeM1In > timeOut)) {
							Helper.showMessage('Error', 'Times must be in order on each work day', null, Ext.MessageBox.ERROR);
							rowEditing.startEdit(selRow, 12);
							return false;
						}

						if ((record.data.tk1Value != null) && (record.data.tk1Value.length > 15)) {
							Helper.showMessage('Error', Helper.getCurrentProjectData() + 'must have a length of 15 or less on ' + record.data.shootDate, null, Ext.MessageBox.ERROR);
							rowEditing.startEdit(selRow, 6);
							return false;
						}
					}
					i++;
				}
			}
		}
		return true;
	},

	beforeSaveClick: function(btn, e) {
		var me = this;
		var clientReqCheckDate = me.lookupReference('txtClientRequstedCheckDate');
		var today = Ext.Date.clearTime(new Date());
		var timestamp = new Date(new Date());
		if (!Helper.isClientUser()) {
			if (clientReqCheckDate.getRawValue() != "") {
				if (clientReqCheckDate.getRawValue() <= Ext.Date.format(timestamp, 'Y-m-d')) {
					// 1. Show warning message
					var checkPrintDateField = this.lookupReference('txtcheckPrintDate');
					if (checkPrintDateField) {
						checkPrintDateField.setValue(today);
					}
					var tomorrow = Ext.Date.add(today, Ext.Date.DAY, 1);
					clientReqCheckDate.setValue(tomorrow);
					Ext.Msg.show({
						title: 'Information',
						message: 'The entered Client Requested Deposit Date is in the past. ' +
							'The system has defaulted the Check Print Date to today. ' +
							'Please contact the client to confirm the correct deposit date.',
						buttons: Ext.Msg.OK,
						icon: Ext.Msg.INFO,
						fn: function(btnText) {
							me.onSaveValidateForm(btn, e);
						}
					});
				} else {
					me.onSaveValidateForm(btn, e);
				}
			} else {
				me.onSaveValidateForm(btn, e);
			}
		} else {
			me.onSaveValidateForm(btn, e);
		}
	},

	onSelectBatchType : function(cmb, record, eOpts) {
		var me = this;
		if (cmb.getValue() == 'Adjustment' || cmb.getValue() == 'Reissue-Checks') {
			me.lookupReference('txtSubmittedDate').enable();
		} else {
			me.lookupReference('txtSubmittedDate').disable();
		}
		if (!Helper.isClientUser()) {
			if (cmb.getValue() == 'Adjustment') {
				me.lookupReference('arrivalMethodCmb').setValue(7);
				me.lookupReference('arrivalMethodCmb').disable();
			}
		}
	},
	onArrivalDateChange :function() {
		var me = this;
		me.currentForm = me.lookupReference('batchesForm');
		me.currentGrid = me.lookupReference('batchesGrid');
		var txtArrivalDate = me.lookupReference('txtArrivalDate').getValue();
		var nextWorkingDayFound = false;
		var nextWorkingDate = txtArrivalDate;
		var dateCounter = 1;
		var selectedRecord = me.currentGrid.getSelection()[0];
		if(txtArrivalDate != null && selectedRecord != null){
			while (!nextWorkingDayFound) {
				if(txtArrivalDate.getDate() + dateCounter == 32){
					txtArrivalDate = nextWorkingDate;
					dateCounter = 1
				}
				if(nextWorkingDate.getDay() == 0 && dateCounter == 2){
					dateCounter = 1
				}
				nextWorkingDate.setDate(txtArrivalDate.getDate() + dateCounter);
				dateCounter++;
				if (!me.isDateOnWeekend(nextWorkingDate)) {
					nextWorkingDayFound = true;
				}
			}
			if(selectedRecord.getData().isEtcBatch && selectedRecord.getData().isDueDateNull){
				me.lookupReference('txtDueDate').reset();
			}

			if(selectedRecord.getData().isEtcBatch && me.lookupReference('txtDueDate').getValue() == null){
				me.lookupReference('txtDueDate').setValue(nextWorkingDate);
			}
		}
		var arrivalTime = me.lookupReference('txtArrivalTime').getValue();
		var arrivalDateValue = me.lookupReference('txtArrivalDate').getValue();
		if (arrivalDateValue && arrivalTime) {
			var isValidTime = me.isValidTimeFormat(arrivalTime);
			var isValidDate = me.isValidArrivalDate(Ext.Date.format(arrivalDateValue, 'Y-m-d'));
			if (isValidTime && isValidDate) {
				var time = me.normalizeTime(arrivalTime);
				me.calculateDueDate(arrivalDateValue, time);
			}
		}
	},

	calculateDueDate : function(arrivalDate, arrivalTime) {
		var me = this;
		var dueDate = null;
		var paramsObject = {
			arrivalDate: Ext.Date.format(arrivalDate, 'Y-m-d'), // e.g. "2025-07-24"
			arrivalTime: arrivalTime
		};
		Ext.Ajax.request({
			url: 'batchController/calculateDueDate',
			method: 'GET',
			timeout : 360000,
			params : paramsObject,
			success: function(response) {
				var dueDate = response.responseText;
				var dueDateField = me.lookupReference('txtDueDate');
				dueDateField.setValue(dueDate);
			}
		});
	},

	isDateOnWeekend : function(date) {
		if (date.getDay() == 6 || date.getDay() == 0)
			return true;
		else
			return false;
	},

	onUploadToFMSBtnClick: function (btn) {
		var me = this;
		var uploadSearchWindow = Ext.create('CapsPay.view.common.uploadsearch.UploadToFMSSearch');
		var uploadSearchController = uploadSearchWindow.getController();
		uploadSearchController.tbUploadToFMSBtn = btn;
		uploadSearchController.batchId = me.batchId;
		uploadSearchController.getFilesUploadedToFMS(me.batchId);
	},
	onBatchesDefaultBtnClick: function (btn) {
		var me = this;
		var batchDefaultWindow = Ext.create('CapsPay.view.mainview.project.batches.BatchDefaults');
	},

	onFileImportClick : function(btn) {
		var me = this;
		var url = new URL('https://www.google.com');
		window.open(url, '_blank');
		return;
	},

	afterPayrollSourceCmbRender : function() {
		if (!Helper.isClientUser()) {
			var me = this;
			me.lookupReference('payrollSourceCmb').setValue(14);
			me.lookupReference('payrollSourceCmb').disable();
		}
	},

	loadProjectSpecialRule: function(clientId, projectId) {
		var me = this;
		me.lookupReference('projectSpecialRuleIdCmb').getStore().removeAll();
		if(Ext.isEmpty(clientId) && Ext.isEmpty(projectId)) {
			return;
		}
		var projectSpecialRule = me.getStore('specialRuleComboList');
		projectSpecialRule.getProxy().setExtraParams({
			'clientId' : clientId,
			'projectId' : projectId
		});
		projectSpecialRule.load();
	},

	isValidTimeFormat : function(timeStr) {
		if (typeof timeStr !== 'string') return false;

		var timeRegex = /^([01]?\d|2[0-3]):[0-5]\d$/; // Matches "HH:mm" in 24-hour format
		if (!timeRegex.test(timeStr)) {
			return false;
		}

		// Extra validation if you want to be strict:
		var parts = timeStr.split(':');
		var hour = parseInt(parts[0], 10);
		var minute = parseInt(parts[1], 10);

		return hour >= 0 && hour <= 23 && minute >= 0 && minute <= 59;
	},

	normalizeTime : function(timeStr) {
		var parts = timeStr.split(':');
		var hour = ('0' + parseInt(parts[0], 10)).slice(-2);
		var minute = parts[1];
		return hour + ':' + minute;
	},

	isValidArrivalDate : function (dateStr) {
		var dateRegex = /^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$/;
		if (!dateRegex.test(dateStr)) {
			return false;
		}
		return true;
	},

	onTaxFrequencysSelect : function() {
		var me = this;
		me.isUpdateTimecardsTaxFrequency = true;
	},

	updateTaxFrequenciesForTimecards : function(taxFrequency) {
		var me = this;
		var batchId = me.lookupReference('batchNumber').getValue();
		var paramsObject = {
			batchId: batchId,
			taxFrequency: taxFrequency
		}
		Ext.Ajax.request({
			url: 'batchController/updateTaxFrequenciesForTimecards',
			method: 'POST',
			timeout : 360000,
			params : paramsObject,
			success: function (response) {
				var taxFrequency = response.responseText;
				me.lookupReference('taxFrequencyCombo').setValue(taxFrequency);
			}
		});
	},

	onClientRequestedDateChange : function() {
		var me = this;
		var txtClientRequestDate = me.lookupReference("txtClientRequstedCheckDate").getValue();
		var clientReqDate = Ext.Date.format(txtClientRequestDate, 'Y-m-d');
		var checkDate = me.onClientReqDateUpdated(clientReqDate);
		var checkPrintDate = me.lookupReference('txtcheckPrintDate');
		checkPrintDate.setValue(checkDate);
	},

	toDate: function (v) {
		if (Ext.isDate(v)) return v;
		if (Ext.isString(v)) {
			return Ext.Date.parse(v, 'Y-m-d');
		}
		return null;
	},

	onClientReqDateUpdated : function (clientReqDate) {
		var me = this;
		var date = me.toDate(clientReqDate);
		if (!clientReqDate) {
			return null;
		}
		var dow = date.getDay(); // 0=Sun ... 6=Sat
		var delta = 0;

		switch (dow) {
			case 1: delta = -3; break;
			case 2:
			case 3:
			case 4:
			case 5: delta = -1; break;
			case 6: delta = -2; break;
			case 0: delta = -3; break;
		}

		return Ext.Date.add(date, Ext.Date.DAY, delta);
	},

	onCheckPrintDateUpdated : function () {
		var me = this;
		var batchId = me.lookupReference('batchNumber').getValue();
		if (batchId != undefined) {
			me.isUpdateCheckPrintDateChanged = true;
		}
	},

	onClientReqDateAfterRender : function (field, eOpts) {
		var today = new Date();
		var day = today.getDay();

		if (day === 6) { // Saturday
			minDate = Ext.Date.add(today, Ext.Date.DAY, 3); // Tuesday
		} else if (day === 0) { // Sunday
			minDate = Ext.Date.add(today, Ext.Date.DAY, 2); // Tuesday
		} else {
			minDate = Ext.Date.add(today, Ext.Date.DAY, 1); // Tomorrow
		}

		var maxDate = Ext.Date.add(minDate, Ext.Date.DAY, 30);
		//var lastDayOfMonth = new Date(today.getFullYear(), today.getMonth(),tomorrow.getDate()+30, 0);
		field.setMinValue(minDate);
		field.setMaxValue(maxDate);
	},

	onCheckPrintDateAfterRender : function (field, eOpts) {
		var today = new Date();
		var lastDayOfMonth = new Date(today.getFullYear(), today.getMonth(),today.getDate()+30, 0);
		field.setMinValue(today);
		field.setMaxValue(lastDayOfMonth);
	},

	updateCheckPrintDateForInvoices : function(batchId, checkPrintDate) {
		var paramsObject = {
			batchId: batchId,
			checkPrintDate: checkPrintDate
		}
		Ext.Ajax.request({
			url: 'batchController/updateCheckPrintDateForInvoices',
			method: 'POST',
			timeout: 360000,
			params: paramsObject,
			success: function (response) {

			}
		});
	},

	getIsStandardTimeData : function(projectId) {
		var me = this;
		var paramsObject = {
			projectId : projectId
		};

		Ext.Ajax.request({
			url : 'batchController/getIsStandardTimeData',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				var segBtn = Ext.ComponentQuery.query('segmentedbutton[reference=batchTimeFormatToggle]')[0];
				var standardFlag = parseInt(response.responseText, 10);
				if (segBtn) {
					// set the correct pressed item based on API value
					segBtn.setValue(standardFlag);

					// also update active/inactive styles
					segBtn.items.each(function(item) {
						if (item.value == standardFlag) {
							item.addCls('seg-btn-active');
							item.removeCls('seg-btn-inactive');
						} else {
							item.addCls('seg-btn-inactive');
							item.removeCls('seg-btn-active');
						}
					});
					me.lookupReference('batchTimeFormatToggle').enable();
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	isLineProducerAndMpApproved : function(projectId, is111LineProducerOtApproved, is111MpApproved, fromOnGridSelected) {
		var me = this;
		var paramsObject = {
			projectId : projectId
		};

		Ext.Ajax.request({
			url : 'batchController/isLineProducerAndMpApproved',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				try {
					var data = Ext.decode(response.responseText);
					if(fromOnGridSelected) {
						if (data.otruleIs111LineProducerOtApproved == 1) {
							me.lookupReference('is111LineProducerOtApproved').setValue(is111LineProducerOtApproved);
						} else {
							if (is111LineProducerOtApproved == 1) {
								me.lookupReference('is111LineProducerOtApproved').setValue(is111LineProducerOtApproved);
							} else {
								me.lookupReference('is111LineProducerOtApproved').hide();
							}
						}

						if (data.mpruleIs111MpApproved == 1) {
							me.lookupReference('is111MpApproved').setValue(is111MpApproved);
						} else {
							if (is111MpApproved == 1) {
								me.lookupReference('is111MpApproved').setValue(is111MpApproved);
							} else {
								me.lookupReference('is111MpApproved').hide();
							}
						}
					} else {
						if (data.otruleIs111LineProducerOtApproved == 1) {
							me.lookupReference('is111LineProducerOtApproved').setValue(data.clIs111LineProducerOtApproved);
						} else {
							if (data.clIs111LineProducerOtApproved == 1) {
								me.lookupReference('is111LineProducerOtApproved').setValue(data.clIs111LineProducerOtApproved);
							} else {
								me.lookupReference('is111LineProducerOtApproved').hide();
							}
						}

						if (data.mpruleIs111MpApproved == 1) {
							me.lookupReference('is111MpApproved').setValue(data.clIs111MpApproved);
						} else {
							if (data.clIs111MpApproved == 1) {
								me.lookupReference('is111MpApproved').setValue(data.clIs111MpApproved);
							} else {
								me.lookupReference('is111MpApproved').hide();
							}
						}
					}
				} catch (ex) {
					// Hide the progress bar upon success of operation
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	}
});

