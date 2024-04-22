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
		if (!currentForm.isValid()) {
			return;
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

			me.lookupReference('batchTypeColumn').hide();
			me.lookupReference('notesColumn').hide();
			me.lookupReference('dueDateColumn').hide();
			me.lookupReference('payrollSourceCmb').hide();
			var batchStatusListStore = me.getStore('batchStatusList');
			batchStatusListStore.remove(batchStatusListStore.getById('Submitted-ING'));
			batchStatusListStore.remove(batchStatusListStore.getById('In Progress-ING'));
			batchStatusListStore.remove(batchStatusListStore.getById('Completed-ING'));
			batchStatusListStore.remove(batchStatusListStore.getById('Error-ING'));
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
		if (isExternalUser != null && isExternalUser == 0){
			me.lookupReference('txtArrivalTime').setValue(Ext.Date.format((Ext.Date.add(new Date(), Ext.Date.DAY, 0)), 'H:i'));
		}
		var reportGroupStore =  me.getStore('reportGroupComboList')
		reportGroupStore.getProxy();
		reportGroupStore.load();
		me.lookupReference('batchesDefaultBtn').disable();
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
		if (isClear == true) {
			me.enableOrDisableButtons(false, true, true, true, true, true, true);
		}
		me.setShootDateField();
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
		if ((Helper.getLoginData() != null) && (Helper.getLoginData().officeId > 0)) {
			me.lookupReference('processingOfficeCmb').setValue(Helper.getLoginData().officeId);
			me.lookupReference('officeInvoiceCmb').setValue(Helper.getLoginData().officeId);
		} else {
			me.setDefaultOffice();
		}
		if (!Helper.isClientUser()) {
			me.lookupReference('isInternalUseCb').setValue(1);
		}
		if (isExternalUser != null && isExternalUser == 0){
			me.lookupReference('txtArrivalTime').setValue(Ext.Date.format((Ext.Date.add(new Date(), Ext.Date.DAY, 0)), 'H:i'));
		}
		if(Helper.getCurrentProjectData().reportGroupId != null && Helper.getCurrentProjectData().reportGroupId > 0){
			me.lookupReference('reportGroupCmb').setValue(Helper.getCurrentProjectData().reportGroupId);
		}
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
			selectedRecord.data.batchStatus.toUpperCase() == 'OPEN' ? me.lookupReference('batchesDefaultBtn').enable() : me.lookupReference('batchesDefaultBtn').disable();
			var isExternalUser = (Helper.isClientUser() || Helper.isExternalUser()) ? 1 :0;
			// store feeTypeId
			me.batchId = selectedRecord.get('batchId');

			me.currentForm = me.lookupReference('batchesForm');

			// load record in form

			me.currentForm.loadRecord(selectedRecord);

			if (isExternalUser == 0){
				me.lookupReference('locationCmb').setValue(selectedRecord.getData().projectLocationId);
			}

			if(selectedRecord.getData().arrivalTime){
				me.lookupReference('txtArrivalTime').setValue(selectedRecord.getData().arrivalTime);
			}
			if(selectedRecord.getData().arrivalDate){
				me.lookupReference('txtArrivalDate').setValue(Ext.Date.parse(selectedRecord.getData().arrivalDate, "Y-m-d H:i:s"));
			}

			if (selectedRecord.get('batchStatus') != null && selectedRecord.get('batchStatus') != 'Open') {
				me.lookupReference('BatchTypeCmb').disable();
				me.lookupReference('payrollSourceCmb').disable();
			} else {
				me.lookupReference('BatchTypeCmb').enable();
				me.lookupReference('payrollSourceCmb').enable();
			}
			if (selectedRecord.get('batchStatus') == 'Completed' ||
				selectedRecord.get('batchStatus') == 'Submitted' ||
				selectedRecord.get('batchStatus') == 'InReview' ||
				selectedRecord.get('batchStatus') == 'Submitted-ING' ||
				selectedRecord.get('batchStatus') == 'In Progress-ING' ||
				selectedRecord.get('batchStatus') == 'Error-ING' ||
				selectedRecord.get('batchStatus') == 'Completed-ING' ) {
				me.lookupReference('payrollSourceCmb').enable();
			}

			if ((!Ext.isEmpty(selectedRecord.get('batchStatus'))
					&& (selectedRecord.get('batchStatus') == 'Submitted' || selectedRecord.get('batchStatus') == 'InReview' || selectedRecord.get('batchStatus') == 'Rejected'))
				&& (Ext.isEmpty(selectedRecord.get('payrollSourceId')) || selectedRecord.get('payrollSourceId') == 0)
				&& (!Ext.isEmpty(selectedRecord.get('source')) && selectedRecord.get('source') == 'ETC')) {
				me.lookupReference('payrollSourceCmb').setValue(6);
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
			});

		}
	},

	onClearBtnClick : function() {
		var me = this;
		me.resetFormData(true);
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
		me.lookupReference('projectSpecialRuleIdCmb').getStore().load();
		me.lookupReference('defaultWorkZoneCmb').getStore().load();
		me.lookupReference('clientProductionJobNumberCmb').getStore().load();
		me.getStore('workLocationComboList').load();
		me.lookupReference('batchDefaultListGrid').getStore().removeAll();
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
		}
		// Mixin - function to save the form
		if (me.currentForm.isValid() && me.isBatchValid()) {
			if (formFieldValues.batchId != null && formFieldValues.batchId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, true, false);
			} else { // new record saving
				if(isExternalUser == 1){
					Ext.Msg.show({
						title : 'Info',
						msg :  'Please click submit to CAPS once you are completed with the timecard entries. In order for CAPS to begin the review process of this payroll you MUST provide the original timecards to CAPS and notify your CAPS Coordinator',
						buttons : Ext.Msg.OK,
						icon : Ext.Msg.INFO,
						fn : function(btn) {
							if (btn === 'ok') {
								me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false, false, true);} else {
								return;
							}
						}
					});
				} else {
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false, false, true);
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
		formValues.dueDate = batchesForm1.dueDate;
		formValues.payDate = me.lookupReference('payDate').getValue();
		formValues.isAllowPremiumOT = batchesForm1.isAllowPremiumOT;
		formValues.submittedDate = me.lookupReference('txtSubmittedDate').getValue();
		formValues.arrivalDate = me.lookupReference('txtArrivalDate').getValue();
		formValues.payrollSourceId = me.lookupReference('payrollSourceCmb').getValue();
		formValues.isDoNotDisplayChecks = batchesForm1.isDoNotDisplayChecks;
		formValues.eCAD = batchesForm1.eCAD;
		formValues.liveChecksOnly = batchesForm1.liveChecksOnly;
		formValues.payrollInputId = me.lookupReference('payrollInputId').getValue();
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
		var timestamp = new Date(new Date());
		if (!Helper.isClientUser()) {
			if (txtDueDate.getRawValue().length < 10) {
				Helper.showMessage('Error', 'You must enter a due date for the batch as MM/DD/YYYY', null, Ext.MessageBox.ERROR);
				txtDueDate.focus();
				return false;
			}
			if (txtArrivalDate.getRawValue().length < 8 || txtArrivalTime.getRawValue().length <= 0) {
				Helper.showMessage('Error', 'This batch can not be saved without an arrival date and time', null, Ext.MessageBox.ERROR);
				txtArrivalDate.focus();
				return false;
			}
			var isValid = /^([0-1]?[0-9]|2[0-3]):[0-5]?[0-9]$/.test(txtArrivalTime.getRawValue());

			if(!isValid){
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
			if(dayCount>10){
				Helper.showMessage('Error', 'Arrival Date cannot be more than 10 days prior of current date.', null, Ext.MessageBox.ERROR);
				txtArrivalDate.focus();
				return false;
			}
			if ((txtArrivalDate.getRawValue() > Ext.Date.format(timestamp ,'Y-m-d')) ||
				(txtArrivalDate.getRawValue() == Ext.Date.format(timestamp ,'Y-m-d') && arrivalTime > Ext.Date.format(timestamp ,'H:i'))){
				Helper.showMessage('Error', 'The Arrival Date and Time entered cannot be future date and/or time', null, Ext.MessageBox.ERROR);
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
		}
		else {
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

	onSelectBatchType : function(cmb, record, eOpts) {
		var me = this;
		if (cmb.getValue() == 'Adjustment' || cmb.getValue() == 'Reissue-Checks') {
			me.lookupReference('txtSubmittedDate').enable();
		} else {
			me.lookupReference('txtSubmittedDate').disable();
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
		var ctlr = uploadSearchWindow.getController();
		ctlr.tbUploadToFMSBtn = btn;
	},
	onBatchesDefaultBtnClick: function (btn) {
		var me = this;
		var batchDefaultWindow = Ext.create('CapsPay.view.mainview.project.batches.BatchDefaults');
		batchDefaultWindow.show();
	},
	onAddPayType: function (btn) {
		var me = this;
		//me.lookupReference('paytype6').show();
		switch (me.addCount) {
			case 0:
				me.lookupReference('paytype6').show();
				me.addCount++;
				break;
			case 1:
				me.lookupReference('paytype7').show();
				me.addCount++;
				break;
			case 2:
				me.lookupReference('paytype8').show();
				me.addCount++;
				break;
			case 3:
				me.lookupReference('paytype9').show();
				me.addCount++;
				break;
			case 4:
				me.lookupReference('paytype10').show();
				me.addCount++;
				break;
			default:
				break;
		}
	},
	onGridClick: function () {
		var me = this;
	},
	onGridItemDblClick: function (grid, record, item, index, e, eOpts) {
		var me = this;
	},
	onGridItemClick: function (grid, record, item, index, e, eOpts) {
		var me = this;
	},

	workLocationRenderer: function (value, metaData, record, rowIndex, colIndex, store, view) {
		var me = this;
		var workLocationList = me.getStore('workLocationList');
		var workLocationIndex = workLocationList.findExact('workLocation', value);
		if (workLocationIndex < 0) {
			return "";
		}
		return workLocationList.getAt(workLocationIndex).get('workLocationDesc');
	},
	onEnterPayTypeDetailByPayType: function (field, e) {
		var me = this;
		if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
			me.getPayTypeDetailByPayType();
		}
	},
	getPayTypeDetailByPayType: function (fieldRef) {
		var me = this;
		if (me.lookupReference(fieldRef).getValue() != "") {
			var payTypeStore = Helper.getStoreObject("payTypeController/getPayTypeDetailByPayType", 'CapsPay.model.timecard.PayType', {
				'payType': me.lookupReference(fieldRef).getValue()
			}, false);
			payTypeStore.load(function (records, operation, success) {
				if (success && operation._response.responseText != '') {
					var payTypeRecord = Ext.decode(operation._response.responseText);
					if (payTypeRecord[0] != undefined) {
						me.payTypeInformation = payTypeRecord[0];
						me.lookupReference(fieldRef).setValue(payTypeRecord[0].payType);
						fieldRef.endsWith("1") ? me.lookupReference('payTypeDescription1').setValue(payTypeRecord[0].description) : fieldRef.endsWith("2") ? me.lookupReference('payTypeDescription2').setValue(payTypeRecord[0].description) : fieldRef.endsWith("3") ? me.lookupReference('payTypeDescription3').setValue(payTypeRecord[0].description) : fieldRef.endsWith("4") ? me.lookupReference('payTypeDescription4').setValue(payTypeRecord[0].description) : fieldRef.endsWith("5") ? me.lookupReference('payTypeDescription5').setValue(payTypeRecord[0].description) : fieldRef.endsWith("6") ? me.lookupReference('payTypeDescription6').setValue(payTypeRecord[0].description) : fieldRef.endsWith("7") ? me.lookupReference('payTypeDescription7').setValue(payTypeRecord[0].description) : fieldRef.endsWith("8") ? me.lookupReference('payTypeDescription8').setValue(payTypeRecord[0].description) : fieldRef.endsWith("9") ? me.lookupReference('payTypeDescription9').setValue(payTypeRecord[0].description) : me.lookupReference('payTypeDescription10').setValue(payTypeRecord[0].description);
						for (var i = 0; i < 10; i++) {
							if (fieldRef.endsWith(i.toString())) {
								me.lookupReference('payTypeDescription'.concat(i)).setValue(payTypeRecord[0].description);
								me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(payTypeRecord[0].payTypeId);
								break;
							}
						}
					}
				}
			});
		} else if (me.lookupReference('payTypeDescription').getValue() == "UNMAPPED") {
			me.lookupReference('payTypeTxtField').setValue('---');
		} else {
			me.lookupReference('payTypeIdTxtField').setValue('');
			me.lookupReference('payTypeTxtField').setValue('');
			me.lookupReference('payTypeDescription').setValue("");
		}
	},
	showPayTypeSearchWindow: function () {
		var me = this;
		var payTypeSearchView = Ext.create('CapsPay.view.mainview.batch.timecards.hourtimecard.PayTypeSearchWindow');
		payTypeSearchViewController = payTypeSearchView.getController();
		// pass parent controller to pop up window
		payTypeSearchViewController.hourcardController = me;
		payTypeSearchViewController.isEnableFringes = me.isEnableFringes;
		var payTypeSearchValue = me.lookupReference('payTypeTxtField').getValue().trim();
		if (payTypeSearchValue != "") {
			payTypeSearchViewController.lookupReference("payTypeTextField").setValue(payTypeSearchValue);
			var payTypeSearchStore = payTypeSearchViewController.getStore('payTypeSearchList');
			payTypeSearchStore.getProxy().setExtraParams({
				'searchByColumn': payTypeSearchViewController.lookupReference('payTypeSearchCombo').getValue(),
				'searchByValue': payTypeSearchValue,
				'isFringeable': (sessionStorage.getItem("tc_forceNoFringeCalculation") == 1 ? null : (me.isEnableFringes ? 0 : 1))
			});
			payTypeSearchStore.load(function (records, operation, success) {
				if (success) {
					if (payTypeSearchStore.getCount() == 0) {
						Helper.showMessage('Error', 'This Pay Type cannot be found or is an Employee Fringe Type. Please enter a valid Pay Type.', null, Ext.MessageBox.ERROR);
					}
				}
			});
		}
	},
	onEnterPayTypeDetailByPayType: function (field, e) {
		var me = this;
		if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
			me.getPayTypeDetailByPayType(field.reference);
		}
	},
	onFindPayTypeBtnClick: function () {
		var me = this;
		me.showPayTypeSearchWindow();
	},
	onPayTypeRecordSelect: function (view, record, item, index, e, eOpts) {
		var me = this;
		if (record != undefined) {
			me.hourcardController.lookupReference('payTypeIdTxtField').setValue(record.get('payTypeId'));
			me.hourcardController.lookupReference('payTypeTxtField').setValue(record.get('payType'));
			me.hourcardController.lookupReference('payTypeDescription').setValue(record.get('description'));
			me.hourcardController.lookupReference('formPayTypeCodeDescription').setValue(record.get('payType') + ' - ' + record.get('description'));
			// close the window
			me.getView().destroy();
		}
	},
	onBatchDefaultsSave: function () {
		var me = this;
		var list = [];
		var batchWorkEndDate = "";
		var modifiedRecords = me.lookupReference('batchDefualtsFGrid').getStore().getModifiedRecords();
		var batchWorkStartDate = Ext.Date.format(new Date(modifiedRecords[0].data.workStartDate), 'Y-m-d');
		var batchId = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data.batchId;
		for (var i = modifiedRecords.length; i > 0; i++) {
			if (modifiedRecords[i - 1].data.workStartDate != "" && modifiedRecords[i - 1].data.workStartDate != "") {
				batchWorkEndDate = Ext.Date.format(new Date(modifiedRecords[i - 1].data.workEndDate), 'Y-m-d');
				break;
			}
		}
		for (var i = 0; i < modifiedRecords.length; i++) {
			if (modifiedRecords[i].data.workStartDate != "" && modifiedRecords[i].data.workEndDate != "") { // need to add projectlocatioid tooo
				for (var j = 1; j < 11; j++) {
					var selectedData = {};
					if (me.lookupReference('payTypeIdTxtField'.concat(j)).getValue() != undefined && modifiedRecords[i].get('payUnits'.concat(j)) != 0.00) {
						selectedData.batchGrossDefaultId = modifiedRecords[i].get('batchGrossDefaultId');
						selectedData.batchId = batchId;
						selectedData.projectLocationId = 895164;
						selectedData.isCombinedToOneLine = me.lookupReference('isCombinedToOneLine').getValue() == true ? 1 : 0;
						selectedData.isExcludeWeekends = me.lookupReference('isExcludeWeekends').getValue() == true ? 1 : 0;
						selectedData.workStartDate = Ext.Date.format(new Date(modifiedRecords[i].data.workStartDate), 'Y-m-d');
						selectedData.workEndDate = Ext.Date.format(new Date(modifiedRecords[i].data.workEndDate), 'Y-m-d');
						selectedData.batchWorkStartDate = batchWorkStartDate;
						selectedData.batchWorkEndDate = batchWorkEndDate;
						selectedData.paymentTypeId = me.lookupReference('payTypeIdTxtField'.concat(j)).getValue();
						selectedData.paymentType = me.lookupReference('payTypeTxtField'.concat(j)).getValue();
						if (me.lookupReference('amt'.concat(j)).getValue()) {
							selectedData.grossAmount = modifiedRecords[i].get('payUnits'.concat(j))
							selectedData.grossUnits = 0;
						} else {
							selectedData.grossAmount = 0;
							selectedData.grossUnits = modifiedRecords[i].get('payUnits'.concat(j))
						}
						list.push(selectedData);
					}

				}
			}
		}
		if ( list.length > 0){
			Ext.Ajax.request({
				url : 'batchController/saveOrUpdateBatchDefaultDetail',
				timeout : 360000,
				method : 'POST',
				jsonData : list,
				success : function(response, opts) {
					var batchId = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data.batchId;
					for(var i=1;i<11;i++){
						me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
						me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
						me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
						me.lookupReference('amt'.concat(i)).setValue(null);
					}
					me.loadBatchDefaults(batchId);
				},	failure : function(response) {
					if (response.responseText) {
						Ext.Msg.alert('Error', response.responseText);
					}
				}
			});
		}
	},

	onAddPayType: function () {
		var me = this;
		switch (me.addCount) {
			case 0:
				me.lookupReference('payUnits6').show();
				me.lookupReference('removePayType').enable();
				me.addCount++;
				break;
			case 1:
				me.lookupReference('payUnits7').show();
				me.addCount++;
				break;
			case 2:
				me.lookupReference('payUnits8').show();
				me.addCount++;
				break;
			case 3:
				me.lookupReference('payUnits9').show();
				me.addCount++;
				break;
			case 4:
				me.lookupReference('payUnits10').show();
				me.lookupReference('addPayType').disable();
				me.addCount++;
				break;
			default:

				break;

		}
	},
	onRemovePayType: function () {
		var me = this;
		switch (me.addCount) {
			case 1:
				me.lookupReference('payUnits6').hide();
				me.lookupReference('removePayType').disable();
				me.addCount--;
				break;
			case 2:
				me.lookupReference('payUnits7').hide();
				me.addCount--;
				break;
			case 3:
				me.lookupReference('payUnits8').hide();
				me.addCount--;
				break;
			case 4:
				me.lookupReference('payUnits9').hide();
				me.addCount--;
				break;
			case 5:
				me.lookupReference('payUnits10').hide();
				me.lookupReference('addPayType').enable();
				me.addCount--;
				break;
			default:
				break;
		}
	},
	loadBatchDefaultGrid: function () {
		var me = this;
		var startDate = me.lookupReference('startDate').getValue();
		var endDate = me.lookupReference('endDate').getValue();
		var workStartDate = Ext.Date.format(startDate, 'D m/d/Y');
		if (endDate < startDate) {
			Helper.showMessage('Error', 'End Date cannot be less than Start Date', null, Ext.MessageBox.ERROR);
			me.lookupReference('endDate').setValue('');
			return;
		}
		var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
		var isCombined = me.lookupReference('isCombinedToOneLine').getValue();
		var isExcludeWeekends = me.lookupReference('isExcludeWeekends').getValue();
		gridData.removeAll();
		if (isCombined) {
			me.addBatchRecord(workStartDate, endDate);
		} else {
			var diff = Ext.Date.diff(startDate, endDate, 'd');
			for (var i = 0; i <= diff; i++) {
				if (!isExcludeWeekends || ![0, 6].includes(new Date(workStartDate).getDay())) {
					me.addBatchRecord(workStartDate, workStartDate);
				}
				workStartDate = Ext.Date.format(Ext.Date.add(workStartDate, Ext.Date.DAY, 1), 'D m/d/Y');
			}
		}
	},
	addBatchRecord: function (workStartDate, endDate) {
		var me = this;
		var gridStore = me.lookupReference('batchDefualtsFGrid').getStore();
		var record = Ext.create('CapsPay.model.project.BatchGrossDefaults', {
			workStartDate: workStartDate,
			workEndDate: endDate,
			workLocation: null
		});
		gridStore.add(record);
	},
	onEndDateChange: function () {
		var me = this;
	    me.dateValidations();
	},
	onCombineToOneLine: function () {
		var me = this;
		var isCombined = me.lookupReference('isCombinedToOneLine').getValue();
		if(me.lookupReference('startDate').getValue() != undefined && me.lookupReference('endDate').getValue() != undefined){
			me.dateValidations();
		}
	},
	onExcludeWeekends: function () {
		var me = this;
		if(me.lookupReference('startDate').getValue() != undefined && me.lookupReference('endDate').getValue() != undefined){
			me.dateValidations();
		}
	},
	onBatchDefaultsAfterRender: function () {
		var me = this;
		var selectedRecord = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data;
		var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
		me.lookupReference('startDate').setValue(selectedRecord.workStartDate);
		me.lookupReference('isExcludeWeekends').setValue(selectedRecord.isExludeWeekend);
		me.lookupReference('isCombinedToOneLine').setValue(selectedRecord.isCombinedToOneLine);
		selectedRecord.isCombinedToOneLine ? me.lookupReference('Duplicate').enable() : me.lookupReference('CopyDown').enable();
		me.lookupReference('removePayType').disable();
		me.lookupReference('removeRow').disable();
		me.lookupReference('Duplicate').disable();
		me.lookupReference('CopyDown').disable();
		me.loadBatchDefaults(selectedRecord.batchId);
		var locStore = me.getStore('projectLocationComboList');
		locStore.getProxy().setExtraParams({
			'projectId' : 81606,
			'isExternalUser' : 0
		});
		locStore.load();
		me.lookupReference('endDate').focus();
	},
	onStartDateChange: function () {
		var me = this;
		me.dateValidations();
	},
	dateValidations: function (startDate, endDate) {
		var me = this;
		var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
		if(me.lookupReference('startDate').getValue() != undefined && me.lookupReference('endDate').getValue() != undefined){
			var startDate = me.lookupReference('startDate');
			var maxDate = new Date();
			var minDate = new Date();
			minDate.setDate(minDate.getDate() - 180);
			maxDate.setDate(maxDate.getDate() + 180);
			if (startDate.getValue() > maxDate || startDate.getValue() < minDate) {
				Helper.showMessage('Warning', 'Work Start Date is 6 months before/after the current date. Please verify.', null, Ext.MessageBox.INFO);
				startDate.focus();
			}else if(me.lookupReference('endDate').getValue() < startDate.getValue()){
				Helper.showMessage('Warning', 'End Date cannot be less than Start Date', null, Ext.MessageBox.ALERT);
				me.lookupReference('endDate').focus();
				return;
			}else{ // doubtful on 18 months range
				if(gridData.length>0 && gridData.items[0].data.workStartDate =="") {
					me.loadBatchDefaultGrid();
				}else{
					Ext.Msg.show({
						title: 'Warning',
						message: 'Do you want to clear the existing data?',
						buttons: Ext.Msg.YESNO,
						icon: Ext.Msg.QUESTION,
						fn: function (btn) {
							if (btn === 'yes') {
								me.lookupReference('batchDefualtsFGrid').getStore().removeAll();
								me.loadBatchDefaultGrid();
							}
						}
					});
				}
			}
		}
	},
	onDuplicate: function () {
		var me = this;
		if(me.lookupReference('isCombinedToOneLine').getValue()) {
			var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection()[0];
			var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
			var index = gridData.length;
			gridData.insert(index, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
			gridData.getAt(index).set('workStartDate', selectedRecord.get('workStartDate') );
			gridData.getAt(index).set('workEndDate', selectedRecord.get('workEndDate'));
			gridData.getAt(index).set('workLocation', selectedRecord.get('workLocation'));
			for(var i=1;i<11;i++){
				gridData.getAt(index).set('payUnits'.concat(i), selectedRecord.get('payUnits'.concat(i)));
			}
		}
	},
	onCopyDown: function () {
		var me = this;
		var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection()[0];
		var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
		var index = gridData.indexOf(selectedRecord.data)+1;
		for (var i = index;i < gridData.length; i++) {
			gridData.getAt(i).set('workLocation', selectedRecord.data.workLocation);
			for (var j = 1; j < 11; j++) {
					gridData.getAt(i).set('payUnits'.concat(j), selectedRecord.get('payUnits'.concat(j)));
			}
		}
	},

	onBatchDefaultsBeforeClose : function () {
		var me = this;
		me.lookupReference('batchDefualtsFGrid').getStore().removeAll();
	},
	onClear : function (){
		var me = this;
		var batchDefaultStore = me.lookupReference('batchDefualtsFGrid').getStore();
	//	me.lookupReference('startDate').setValue(null);
		me.lookupReference('endDate').setValue(null);
		me.lookupReference('isCombinedToOneLine').setValue(false);
		me.lookupReference('isExcludeWeekends').setValue(false);
		batchDefaultStore.removeAll();
		for(var i=1;i<11;i++){
			me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
			me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
			me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
			me.lookupReference('amt'.concat(i)).setValue(null);
		}
		for(var i=0;i<5;i++){
			batchDefaultStore.insert(i, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
		}
	},
	onEnterClick : function (field, e) {
		var me = this;
		var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
		if (e.getKey() == e.ENTER || e.getKey() == e.TAB) {
			gridData.insert(gridData.length, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
		}
	},
	loadBatchDefaults: function (batchId) {
		var me = this;
		var batchGrossListStore = me.getStore('gridrecordlist');
		/*batchGrossListStore.proxy.setUrl('batchController/getBatchGrossDefaultList');
            batchGrossListStore.getProxy().setExtraParams({
                'batchId': batchId
            });
            batchGrossListStore.load(function(records, operation, success) {
                if (success) {
					var a = 0;
                }
            });*/
		var paramsObject = {
			'batchId': batchId
		}
		Ext.Ajax.request({
			url: 'batchController/getBatchGrossDefaultList',
			timeout: 36000,
			method: 'GET',
			params: paramsObject,
			success: function (conn, response, options, eOpts) {
				var data = Ext.decode(conn.responseText);
				var batchDefaultGrid = me.lookupReference('batchDefualtsFGrid');
				var batchDefaultStore = batchDefaultGrid.getStore();

				batchDefaultStore.removeAll();

				if (data.length > 0) {
					var batchDates = data.map(function (item) {
						return item.workStartDate;
					});
					batchDates = Ext.Array.unique(batchDates);
					batchDates.forEach(function (batchDate, j) {
						var record = Ext.create('CapsPay.model.project.BatchGrossDefaults');
						record.commit();
						batchDefaultStore.insert(j, record);
						var count = 0;
						for(var i=0;i<data.length;i++){
							if(batchDates[j] == data[i].workStartDate){
								count++;
								batchDefaultStore.data.getAt(j).set('workStartDate',Ext.Date.format(new Date(data[i].workEndDate),'D m/d/Y'));
								batchDefaultStore.data.getAt(j).set('workEndDate',Ext.Date.format(new Date(data[i].workEndDate),'D m/d/Y'));
								batchDefaultStore.data.getAt(j).set('projectLocationId',data[i].projectLocationId);
								batchDefaultStore.data.getAt(j).set('batchGrossDefaultId',data[i].batchGrossDefaultsId);
								batchDefaultStore.data.getAt(j).set('batchId',data[i].batchId);
								batchDefaultStore.data.getAt(j).set('paymentTypeId',data[i].paymentTypeId);
								if(me.lookupReference('payTypeDescription'.concat(count)).getValue() != undefined ){
									if(me.lookupReference('payTypeDescription'.concat(count)).getValue() == data[i].payDescription){
										batchDefaultStore.data.getAt(j).set('payUnits'.concat(count),data[i].units);
									}else{
										count--;
									}
								} else {
									me.lookupReference('payTypeTxtField'.concat(count)).setValue(data[i].payType);
									me.lookupReference('payTypeIdTxtField'.concat(count)).setValue(data[i].paymentTypeId);
									me.lookupReference('payTypeDescription'.concat(count)).setValue(data[i].payDescription);
									batchDefaultStore.data.getAt(j).set('payUnits'.concat(count), data[i].units);
								}
							}
						}
					})
				}else if (batchDefaultStore.data.length !== 5) {
					batchDefaultStore.removeAll();
					for(var i=1;i<11;i++){
						me.lookupReference('payTypeTxtField'.concat(i)).setValue(null);
						me.lookupReference('payTypeDescription'.concat(i)).setValue(null);
						me.lookupReference('payTypeIdTxtField'.concat(i)).setValue(null);
						me.lookupReference('amt'.concat(i)).setValue(null);
					}
					for (var i = 0; i < 5; i++) {
						batchDefaultStore.insert(i, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
					}
				}
			},
			failure: function (response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	},
	onRefresh: function () {
		var me = this;
		var selectedRecord = Ext.ComponentQuery.query('#batchGridItemId')[0].getSelection()[0].data;
		me.loadBatchDefaults(selectedRecord.batchId);
	},
	onAddRow: function () {
		var me = this;
		var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
		gridData.insert(gridData.length, Ext.create('CapsPay.model.project.BatchGrossDefaults'));
	},
	onBatchDefaultsGridRecordSelect: function (view, record, item, index, e, eOpts) {
		var me = this;
		var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection();
		me.lookupReference('removeRow').enable();
		if (selectedRecord.length == 1) {
			var isCombined = me.lookupReference('isCombinedToOneLine').getValue();
			me.lookupReference('Duplicate').setDisabled(!isCombined);
			me.lookupReference('CopyDown').setDisabled(isCombined);
		}else if(selectedRecord.length ==0){
			me.lookupReference('removeRow').disable();
			me.lookupReference('CopyDown').disable();
			me.lookupReference('Duplicate').disable();
		}
	},
	onRemoveRow: function () {
		var me = this;
		var gridData = me.lookupReference('batchDefualtsFGrid').getStore().data;
		var selectedRecord = me.lookupReference('batchDefualtsFGrid').getSelection();
		for(var i=0;i<selectedRecord.length;i++){
			var index = gridData.indexOf(selectedRecord[i].data);
			gridData.removeAt(index);
		}
	}
});
