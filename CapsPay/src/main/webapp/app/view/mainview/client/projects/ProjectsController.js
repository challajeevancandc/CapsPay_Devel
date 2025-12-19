/**
 * view controller of Projects view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.projects.ProjectsController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.client-projects-viewctrl',
	requires : ['CapsPay.view.common.signatory.SignatorySearchWindow'],
	prevLocation1 : null,
	prevLocation2 : null,
	prevLocation3 : null,
	prevLocation4 : null,
	prevContractType : null,
	isUpdateTimecardsTaxFrequency : false,

	onFindSignatoryBtnClick : function(btn) {
		// To Open the Signatory search window
		var me = this;
		var projectSignatorySearchWindow = Ext.create('CapsPay.view.common.signatory.SignatorySearchWindow');
		var projectSignatorySearchViewController = projectSignatorySearchWindow.getController();
		// pass parent controller to pop up window
		projectSignatorySearchViewController.parentViewController = me;
	},
	

	initViewModel : function(viewModel) {
		var me = this;
		var store = viewModel.getStore('projectsList');
		var contractTypeStore = viewModel.getStore('projectTypeList');
		var billingStore = viewModel.getStore('clientBillingContactComboList');
		var clientProdJobNumberStore = viewModel.getStore('clientProdJobNumberComboList');
		var projectLocation1Store = viewModel.getStore('projectLocation1ComboList');
		var projectLocation2Store = viewModel.getStore('projectLocation2ComboList');
		var projectLocation3Store = viewModel.getStore('projectLocation3ComboList');
		var projectLocation4Store = viewModel.getStore('projectLocation4ComboList');

		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];

		var turnOffPMLogonBtn = Ext.ComponentQuery.query('button[text="Turn Off PM Logon"]', me.getView())[0];

		var grid = me.lookupReference('projectsGrid')
		var startDate = grid.getColumnManager().getHeaderByDataIndex('startDate');
		var estimatedWrapDate = grid.getColumnManager().getHeaderByDataIndex('estimatedWrapDate');
		if (Helper.isClientUser()) {
			me.lookupReference('projectForm2').setVisible(false);
			me.lookupReference('cmbGarnishmentWorkWeek').hide();
			me.lookupReference('txtCreditTerms').hide();
			me.lookupReference('creditTermsHiddenDsp').show();
			me.lookupReference('productLineCmb').hide();
			me.lookupReference('extrasProjectTypeCmb').hide();
			var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
			if (deleteBtn != undefined) {
				deleteBtn.hide();
			}
			if (turnOffPMLogonBtn != undefined) {
				turnOffPMLogonBtn.show();
				turnOffPMLogonBtn.disable();
			}
			me.lookupReference('isExcludeFromWCompValidation').hide();
			me.lookupReference('isUseNondiscretionaryPaycodes').hide();
			if (startDate != null && estimatedWrapDate != null) {
				startDate.setVisible(false); // Hide the column
				estimatedWrapDate.setVisible(false); // Hide the column
			}
			me.lookupReference('source').hide();
		} else {
			me.lookupReference('cmbGarnishmentWorkWeek').show();
			me.lookupReference('txtCreditTerms').show();
			me.lookupReference('creditTermsHiddenDsp').hide();

			if (Helper.isCommercialClient()) {
				me.lookupReference('isWaiveMPCb').hide();
				me.lookupReference('hiddendisplay').show();
			}
			if (turnOffPMLogonBtn != undefined) {
				turnOffPMLogonBtn.hide();
			}
			if (Permission.getIsMasterAdmin()) {
				me.lookupReference('isExcludeFromWCompValidation').show();
			} else {
				me.lookupReference('isExcludeFromWCompValidation').hide();
			}

			if (Permission.getIsMasterAdmin() || Permission.isUserAuthorized('ProjectUseNondiscretionaryPaycodesFlag_RW', null)) {
				me.lookupReference('isUseNondiscretionaryPaycodes').show();
			} else {
				me.lookupReference('isUseNondiscretionaryPaycodes').disable();
			}
			if (startDate != null && estimatedWrapDate != null) {
				startDate.setVisible(true);
				estimatedWrapDate.setVisible(true);
			}
		}
		if (!Permission.isUserAuthorized('ClProject_ProductLine', null)) {
			me.lookupReference('productLineCmb').disable();
		}
		if (!Permission.isUserAuthorized('ClProject_Credit_Terms', null)) {
			me.lookupReference('txtCreditTerms').disable();
		}		
		me.clearFields();

		if (clientCmb.getValue()) {
			store.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : projectCmb.getValue(),
				'isExternalUser' : Helper.isClientUser() ? 1 : 0
			});
			store.load();

			billingStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			billingStore.load();

			clientProdJobNumberStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			clientProdJobNumberStore.load();

			projectLocation1Store.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'isExternalUser' : Helper.isClientUser() ? 1 : 0
			});
			projectLocation1Store.load();

			projectLocation2Store.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'isExternalUser' : Helper.isClientUser() ? 1 : 0
			});
			projectLocation2Store.load();

			projectLocation3Store.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'isExternalUser' : Helper.isClientUser() ? 1 : 0
			});
			projectLocation3Store.load();

			projectLocation4Store.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'isExternalUser' : Helper.isClientUser() ? 1 : 0
			});
			projectLocation4Store.load();
		}

		if (projectCmb.getValue()) {
			contractTypeStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : projectCmb.getValue()
			});
			contractTypeStore.load();
		} else {
			contractTypeStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue()
			});
			contractTypeStore.load();
		}

		var costGroupStore = me.getStore('costGroupComboList');
		// load cost group combo based on eor selection header combo
		if (eorCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			costGroupStore.getProxy().setExtraParams({
				'eorId' : eorCmb.getValue()
			});
			costGroupStore.load();
		}
		me.getIsStandardTimeData(clientCmb.getValue());
		me.isLineProducerAndMpApproved(clientCmb.getValue(), projectCmb.getValue(), 0, 0, false);
		me.loadProjectSpecialRule(clientCmb.getValue(), null);

	},

	onProjectLocation1Select : function(cmb, record, eOpts) {
		var me = this;
		var cmbLocationId1 = me.lookupReference('cmbLocationId1');
		var msg = 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information.';
		if (cmbLocationId1.getRawValue().length > 0 && (cmbLocationId1.getRawValue() == 'Georgia' || cmbLocationId1.getRawValue().toUpperCase() == 'Louisiana'.toUpperCase() || cmbLocationId1.getRawValue().toUpperCase().startsWith('New Jersey'.toUpperCase()) || cmbLocationId1.getRawValue().toUpperCase() == 'Massachusetts'.toUpperCase())) {
			Helper.showMessage('Warning', msg, null, Ext.MessageBox.ALERT);
		}
	},

	onProjectLocation2Select : function(cmb, record, eOpts) {
		var me = this;
		var cmbLocationId2 = me.lookupReference('cmbLocationId2');
		var msg = 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information.';
		if (cmbLocationId2.getRawValue().length > 0 && (cmbLocationId2.getRawValue() == 'Georgia' || cmbLocationId2.getRawValue().toUpperCase() == 'Louisiana'.toUpperCase() || cmbLocationId2.getRawValue().toUpperCase().startsWith('New Jersey'.toUpperCase()) || cmbLocationId2.getRawValue().toUpperCase() == 'Massachusetts'.toUpperCase())) {
			Helper.showMessage('Warning', msg, null, Ext.MessageBox.ALERT);
		}
	},

	onProjectLocation3Select : function(cmb, record, eOpts) {
		var me = this;
		var cmbLocationId3 = me.lookupReference('cmbLocationId3');
		var msg = 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information.';
		if (cmbLocationId3.getRawValue().length > 0 && (cmbLocationId3.getRawValue() == 'Georgia' || cmbLocationId3.getRawValue().toUpperCase() == 'Louisiana'.toUpperCase() || cmbLocationId3.getRawValue().toUpperCase().startsWith('New Jersey'.toUpperCase()) || cmbLocationId3.getRawValue().toUpperCase() == 'Massachusetts'.toUpperCase())) {
			Helper.showMessage('Warning', msg, null, Ext.MessageBox.ALERT);
		}
	},

	onProjectLocation4Select : function(cmb, record, eOpts) {
		var me = this;
		var cmbLocationId4 = me.lookupReference('cmbLocationId4');
		var msg = 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information.';
		if (cmbLocationId4.getRawValue().length > 0 && (cmbLocationId4.getRawValue() == 'Georgia' || cmbLocationId4.getRawValue().toUpperCase() == 'Louisiana'.toUpperCase() || cmbLocationId4.getRawValue().toUpperCase().startsWith('New Jersey'.toUpperCase()) || cmbLocationId4.getRawValue().toUpperCase() == 'Massachusetts'.toUpperCase())) {
			Helper.showMessage('Warning', msg, null, Ext.MessageBox.ALERT);
		}
	},

	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('projectsForm');
		me.currentGrid = me.lookupReference('projectsGrid');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var clientName = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('clientName');
		var userIdPrefix = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('userIdPrefix');
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.clientId = clientCmb.getValue();
		formFieldValues.clientName = clientName;
		if (Permission.isUserAuthorized('ClProject_AllowDuplicateJobNumbers', null)) {
			formFieldValues.duplicateJobNumber = true;
		}
		formFieldValues.productLineId = me.lookupReference('productLineCmb').getValue();
		formFieldValues.creditTerms = me.lookupReference('txtCreditTerms').getValue();
		formFieldValues.userIdPrefix = userIdPrefix;
		formFieldValues.isExternalUser = Helper.isClientUser() ? 1 : 0; // if External user then mail will send
		formFieldValues.isAdmin = Permission.getIsMasterAdmin();
		var cmbLocationId1 = me.lookupReference('cmbLocationId1');
		var cmbLocationId2 = me.lookupReference('cmbLocationId2');
		var cmbLocationId3 = me.lookupReference('cmbLocationId3');
		var cmbLocationId4 = me.lookupReference('cmbLocationId4');
		// Project Location 1 record
		if (cmbLocationId1.getSelectedRecord()) {
			formFieldValues.locationState1 = cmbLocationId1.getSelectedRecord().get('state');
			formFieldValues.locationGeocode1 = cmbLocationId1.getSelectedRecord().get('geocode');
			formFieldValues.locationCountry1 = cmbLocationId1.getSelectedRecord().get('country');
		}
		// Project Location 2 record
		if (cmbLocationId2.getSelectedRecord()) {
			formFieldValues.locationState2 = cmbLocationId2.getSelectedRecord().get('state');
			formFieldValues.locationGeocode2 = cmbLocationId2.getSelectedRecord().get('geocode');
			formFieldValues.locationCountry2 = cmbLocationId2.getSelectedRecord().get('country');
		}
		// Project Location 3 record
		if (cmbLocationId3.getSelectedRecord()) {
			formFieldValues.locationState3 = cmbLocationId3.getSelectedRecord().get('state');
			formFieldValues.locationGeocode3 = cmbLocationId3.getSelectedRecord().get('geocode');
			formFieldValues.locationCountry3 = cmbLocationId3.getSelectedRecord().get('country');
		}
		// Project Location 4 record
		if (cmbLocationId4.getSelectedRecord()) {
			formFieldValues.locationState4 = cmbLocationId4.getSelectedRecord().get('state');
			formFieldValues.locationGeocode4 = cmbLocationId4.getSelectedRecord().get('geocode');
			formFieldValues.locationCountry4 = cmbLocationId4.getSelectedRecord().get('country');
		}
		if (me.isUpdateTimecardsTaxFrequency && formFieldValues.projectId != null && formFieldValues.projectId != '') {
			var taxFrequencyCombo = me.lookupReference('taxFrequencyCombo');
			me.updateTaxFrequenciesForTimecardsAndBatches(taxFrequencyCombo.getValue(), formFieldValues.projectId);
		}
		formFieldValues = me.checkChangeProjectLocation(formFieldValues);
		
		if(formFieldValues.isOnboardedToStudioPlus==undefined){
			projSelected=me.lookupReference('projectsGrid').getSelectionModel().getSelection();
			if(projSelected.length > 0){
				formFieldValues.isOnboardedToStudioPlus=projSelected[0].data.isOnboardedToStudioPlus;
			}
		}
		if(formFieldValues.isWhiteListedInIPCP==undefined){
			projSelected=me.lookupReference('projectsGrid').getSelectionModel().getSelection();
			if(projSelected.length > 0){
				formFieldValues.isWhiteListedInIPCP=projSelected[0].data.isWhiteListedInIPCP;
			}
		}
		if(formFieldValues.ipcpAssessmentType == undefined){
			projSelected=me.lookupReference('projectsGrid').getSelectionModel().getSelection();
			if(projSelected.length > 0){
				formFieldValues.ipcpAssessmentType=projSelected[0].data.ipcpAssessmentType;
			}
		}
		var isNull;
		if(formFieldValues.ipcpAssessmentType == "" || formFieldValues.ipcpAssessmentType == undefined){
			isNull = true;
		}else{
			isNull = false;
		}
		if(formFieldValues.isOnboardedToStudioPlus == 1){	
			if((!isNull && formFieldValues.isWhiteListedInIPCP == 0)||(isNull && formFieldValues.isWhiteListedInIPCP != 0)){
				Helper.showMessage('Info', 'Please select both Onboard To IPCP & Assessment Type', Ext.MessageBox.OK, Ext.MessageBox.INFO);
				return;
			}
		}
		formFieldValues.tenantId = me.lookupReference('tenantId').getValue();
		if(Helper.isClientUser() == 0 && formFieldValues.contractTypeId == 7 && formFieldValues.extrasProjectTypeId == ""){
			Helper.showMessage('Error', 'Please select Extras Project Type', null, Ext.MessageBox.ERROR);
			return;
		}
		var toggle = this.lookupReference('projectTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];
		formFieldValues.isStandardTime = activeVal;
		formFieldValues.is111LineProducerOtApproved = me.lookupReference('is111LineProducerOtApproved').getValue() ? 1 : 0;
		formFieldValues.is111MpApproved = me.lookupReference('is111MpApproved').getValue() ? 1 : 0;
        if (me.currentForm.isValid() && me.isValidate()) {
            if (formFieldValues.projectId != null && formFieldValues.projectId != '') { // update the record
                formFieldValues.source = me.lookupReference('source').getValue();
                me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false, true);
            } else { // new record saving
                formFieldValues.source = Helper.isClientUser() == 1 ? 'CapsPay-Ext' : 'CapsPay-Int';
                me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false, true, false);
            }
        }
	},
	checkChangeProjectLocation : function(selectedRecord) {
		var me = this;
		me.currentLocation1 = null;
		me.currentLocation2 = null;
		me.currentLocation3 = null;
		me.currentLocation4 = null;
		me.currentContractType = null;
		if (!Ext.isEmpty(selectedRecord.locationId1)) {
			me.currentLocation1 = {
				locationId1 : selectedRecord.locationId1,
				locationZip1 : selectedRecord.locationZip1
			};
		}
		if (!Ext.isEmpty(selectedRecord.locationId2)) {
			me.currentLocation2 = {
				locationId2 : selectedRecord.locationId2,
				locationZip2 : selectedRecord.locationZip2
			};
		}
		if (!Ext.isEmpty(selectedRecord.locationId3)) {
			me.currentLocation3 = {
				locationId3 : selectedRecord.locationId3,
				locationZip3 : selectedRecord.locationZip3
			};
		}
		if (!Ext.isEmpty(selectedRecord.locationId4)) {
			me.currentLocation4 = {
				locationId4 : selectedRecord.locationId4,
				locationZip4 : selectedRecord.locationZip4
			};
		}
		if (!Ext.isEmpty(selectedRecord.contractTypeId)) {
			me.currentContractType = {
			contractTypeId : selectedRecord.contractTypeId
			};
		}
		selectedRecord.isLatestProjectLocation1 = Ext.Object.equals(me.prevLocation1, me.currentLocation1) == true ? 0 : 1;
		selectedRecord.isLatestProjectLocation2 = Ext.Object.equals(me.prevLocation2, me.currentLocation2) == true ? 0 : 1;
		selectedRecord.isLatestProjectLocation3 = Ext.Object.equals(me.prevLocation3, me.currentLocation3) == true ? 0 : 1;
		selectedRecord.isLatestProjectLocation4 = Ext.Object.equals(me.prevLocation4, me.currentLocation4) == true ? 0 : 1;
		if(me.prevContractType != null && me.currentContractType != null && me.prevContractType.contractTypeId != null ){
		selectedRecord.isLatestContractType     = Ext.Object.equals(me.prevContractType, me.currentContractType) == true ? 0 : 1;
		selectedRecord.prevContractTypeId 	= me.prevContractType.contractTypeId;
		}
		return selectedRecord;
	},
	// common function to save/update the form
	saveFormDetails : function(currentGrid, currentForm, formFieldValues, isUpdate, isGridListRefresh, isNew) {
		var me = this;
		formFieldValues.deleted = 0;
		if(formFieldValues.source.toUpperCase() === 'FPS'.toUpperCase()){
			formFieldValues.source = 'CapsPayOne';
		}
		if (!currentForm.isValid()) {
			return;
		}
		if (isUpdate) {
			// Showing the progress bar
			//me.showProgressWindow('Updating, please wait...', 'Updating...');
		} else {
			// Showing the progress bar
			 me.showProgressWindow('Saving, please wait...', 'Saving...');
		}
		// code to save record(create/update operation)
		me.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues, isGridListRefresh, isNew);
	},

	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh, isNew) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000, // 120 seconds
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
									var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
									var projectHeaderCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
									if (isNew) {
										if (projectHeaderCombo.getSelectedRecord() != undefined) {
											if (projectHeaderCombo.getValue() == record.projectId) {
												headerController.getTrackingKeyDetail(0, record.projectId, record.trackingKeySetId);
											}
										}
									} else {
										if (projectHeaderCombo.getSelectedRecord() != undefined) {
											if (projectHeaderCombo.getValue() == record.projectId) {
												headerController.clearStoreData(false, true, true);
												headerController.getAllProjectComboList(record.clientId, 0);
											}
										}
									}
								} else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
									var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
									var projectHeaderCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
									headerController.clearStoreData(false, true, true);
									Helper.removeDependentTabItem('isProjectHeaderDependent');
									headerController.getAllProjectComboList(record.clientId, 0);
									localStorage.setItem('projectId', record.projectId);
									Helper.setProjectId(record.projectId);
									projectHeaderCombo.setValue(record.projectId);
									// load the tracking key detail
									headerController.getTrackingKeyDetail(record.clientId, record.projectId, record.trackingKeySetId);
								}
								me.clearFields();
								} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
						if(record.isUpdateFMSOrg){
							me.createOrUpdateProjectFMSOrgDetails(record.projectId);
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

	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('projectsForm'));
		me.loadProjectSpecialRule(Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue(), null);
		me.clearFields();
		me.hideTrackingKeys();
	},

	// Deleting the form
	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('projectsForm');
		me.currentGrid = me.lookupReference('projectsGrid');
		var clientName = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().get('clientName');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		selectedRecord.clientName = clientName;
		if (selectedRecord.isActive == 'Active') {
			selectedRecord.isActive = 1;
		} else {
			selectedRecord.isActive = 0;
		}
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		var store = me.getStore('projectsList');
		me.lookupReference('projectsGrid').getStore().clearFilter();
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		store.getProxy().setExtraParams({
			'clientId' : clientCmb.getValue(),
			'projectId' : null,
			'isExternalUser' : Helper.isClientUser() ? 1 : 0
		});

		store.loadPage(1);

		me.allComboReload();
		me.resetFormFields(me.lookupReference('projectsForm'));

		me.clearFields();
		me.hideTrackingKeys();
	},

	allComboReload : function() {
		var me = this;
		me.lookupReference('contractTypeCmb').getStore().load();
		me.lookupReference('cmbLocationId1').getStore().load();
		me.lookupReference('cmbLocationId2').getStore().load();
		me.lookupReference('cmbLocationId3').getStore().load();
		me.lookupReference('cmbLocationId4').getStore().load();
		me.lookupReference('trackingKeySetIdCmb').getStore().load();
		me.lookupReference('defaultWorkZoneCmb').getStore().load();
		me.lookupReference('amDepartmentCmb').getStore().load();
		me.lookupReference('projectCategoryCmb').getStore().load();
		me.lookupReference('costGroupCmb').getStore().load();
		me.lookupReference('budgetTypeCmb').getStore().load();
		me.lookupReference('hireLocationCmb').getStore().load();
		me.lookupReference('reportGroupIdCmb').getStore().load();
		me.lookupReference('clientBillingContactCmb').getStore().load();
		me.lookupReference('diskFormatIdCmb').getStore().load();
		me.lookupReference('txtCreditTerms').getStore().load();
		me.lookupReference('wcGroupCmb').getStore().load();
		me.lookupReference('clientProductionJobNumberCmb').getStore().load();
		me.loadProjectSpecialRule(Ext.ComponentQuery.query('#headerClientComboItemId')[0].getValue(), null);
	},

	isValidate : function() {
		var me = this;
		var plocation1 = me.lookupReference('cmbLocationId1');
		var plocation2 = me.lookupReference('cmbLocationId2');
		var plocation3 = me.lookupReference('cmbLocationId3');
		var plocation4 = me.lookupReference('cmbLocationId4');
		var plZip1 = me.lookupReference('cmbZip1');
		var plZip2 = me.lookupReference('cmbZip2');
		var plZip3 = me.lookupReference('cmbZip3');
		var plZip4 = me.lookupReference('cmbZip4');
		var TaxIncentiveProject = me.lookupReference('isTaxIncentiveProject').getValue().isTaxIncentiveProject;
		if(Helper.isInternalUser() && (TaxIncentiveProject == undefined || TaxIncentiveProject == null)){
			Helper.showMessage('Error', 'Tax Incentive Project is mandatory field. Please choose either Yes or No', null, Ext.MessageBox.ERROR);
			isTaxIncentiveProject.focus();
			return false;
		}
		if (plocation1.getValue() < 1) {
			Helper.showMessage('Error', 'You must select at least one Project Location before saving', null, Ext.MessageBox.ERROR);
			plocation1.focus();
			return false;
		}

		if ((plocation1.getRawValue().length == 0) && ((plocation2.getRawValue().length > 0) || (plocation3.getRawValue().length > 0) || (plocation4.getRawValue().length > 0))) {
			Helper.showMessage('Error', 'You must enter Project Locations without any gaps', null, Ext.MessageBox.ERROR);
			plocation1.focus();
			return false;
		}

		if ((plocation1.getRawValue().length > 0) && ((plocation2.getRawValue() == plocation1.getRawValue()) && (plZip2.getValue() == plZip1.getValue())) || ((plocation3.getRawValue() == plocation1.getRawValue()) && (plZip3.getValue() == plZip1.getValue()))
				|| ((plocation4.getRawValue() == plocation1.getRawValue()) && (plZip4.getValue() == plZip1.getValue()))) {
			Helper.showMessage('Error', 'You must not enter duplicate Project Locations', null, Ext.MessageBox.ERROR);
			plocation1.focus();
			return false;
		}

		if ((plocation2.getRawValue().length == 0) && ((plocation3.getRawValue().length > 0) || (plocation4.getRawValue().length > 0))) {
			Helper.showMessage('Error', 'You must enter Project Locations without any gaps', null, Ext.MessageBox.ERROR);
			plocation2.focus();
			return false;
		}

		if ((plocation2.getRawValue().length > 0) && ((plocation3.getRawValue() == plocation2.getRawValue()) && (plZip3.getValue() == plZip2.getValue()) || ((plocation4.getRawValue() == plocation2.getRawValue()) && (plZip4.getValue() == plZip2.getValue())))) {
			Helper.showMessage('Error', 'You must not enter duplicate Project Locations', null, Ext.MessageBox.ERROR);
			plocation2.focus();
			return false;
		}

		if ((plocation3.getRawValue().length == 0) && (plocation4.getRawValue().length > 0)) {
			Helper.showMessage('Error', 'You must enter Project Locations without any gaps', null, Ext.MessageBox.ERROR);
			plocation3.focus();
			return false;
		}

		if ((plocation3.getRawValue().length > 0) && ((plocation4.getRawValue() == plocation3.getRawValue()) && (plZip4.getValue() == plZip3.getValue()))) {
			Helper.showMessage('Error', 'You must not enter duplicate Project Locations', null, Ext.MessageBox.ERROR);
			plocation3.focus();
			return false;
		}

		if ((plocation1.getRawValue().length > 0) && Ext.isEmpty(plZip1.getValue())) {
			Helper.showMessage('Error', 'You must enter a zip code for each Project Location', null, Ext.MessageBox.ERROR);
			plZip1.focus();
			return false;
		}
		if ((plocation2.getRawValue().length > 0) && Ext.isEmpty(plZip2.getValue())) {
			Helper.showMessage('Error', 'You must enter a zip code for each Project Location', null, Ext.MessageBox.ERROR);
			plZip2.focus();
			return false;
		}
		if ((plocation3.getRawValue().length > 0) && Ext.isEmpty(plZip3.getValue())) {
			Helper.showMessage('Error', 'You must enter a zip code for each Project Location', null, Ext.MessageBox.ERROR);
			plZip3.focus();
			return false;
		}
		if ((plocation4.getRawValue().length > 0) && Ext.isEmpty(plZip4.getValue())) {
			Helper.showMessage('Error', 'You must enter a zip code for each Project Location', null, Ext.MessageBox.ERROR);
			plZip4.focus();
			return false;
		}

		if ((Helper.isClientUser()) && (me.lookupReference('txtContactEmail').getRawValue().length < 1)) {
			Helper.showMessage('Error', 'You must enter an email address for the project user', null, Ext.MessageBox.ERROR);
			me.lookupReference('txtContactEmail').focus();
			return false;
		}
		if (me.lookupReference('trackingKeySetIdCmb').getRawValue().length < 1) {
			if (Helper.isClientUser()) {
				Helper.showMessage('Error', 'A Tracking Key set has not been defined for this client, so you cannot create a project. Please contact CAPS support', null, Ext.MessageBox.ERROR);
				return false;
			} else {
				Helper.showMessage('Error', 'You must select a Tracking Key set before saving', null, Ext.MessageBox.ERROR);
				me.lookupReference('trackingKeySetIdCmb').focus();
				return false;
			}
		}

		if (me.lookupReference('reportGroupIdCmb').getRawValue().length < 1) {
			if (Helper.isClientUser()) {
				Helper.showMessage('Error', 'A Report Group has not been defined for this client, so you cannot create a project. Please contact CAPS support', null, Ext.MessageBox.ERROR);
				return false;
			} else {
				Helper.showMessage('Error', 'You must select a Report Group', null, Ext.MessageBox.ERROR);
				me.lookupReference('reportGroupIdCmb').focus();
				return false;
			}
		}
		if (!Helper.isClientUser()) {
			if (me.lookupReference('amDepartmentCmb').getRawValue().length < 1) {
				Helper.showMessage('Error', 'You must select a Department', null, Ext.MessageBox.ERROR);
				me.lookupReference('amDepartmentCmb').focus();
				return false;
			}
		}
		if (me.lookupReference('isActiveRef').getValue() == 0) {
			var endDate = me.lookupReference('projectEndDate').getValue();
			if (endDate != null && endDate != '' && endDate > new Date()) {
				Helper.showMessage('Error', 'You cannot inactivate a project before the Project End Date.', null, Ext.MessageBox.ERROR);
				return false;
			}
		}
		return true;
	},

	onProjectTypeSelect : function(cmb, record, eOpts) {
		var me = this;
		if (!Helper.isClientUser()) {
			var workZoneStore = me.getStore('defaultWorkZoneComboList');
			workZoneStore.getProxy().setExtraParams({
				'contractType' : cmb.getRawValue(),
				'unionLocalId' : 0
			});
			workZoneStore.load();
		}
		var contractType = me.lookupReference('contractTypeCmb').getRawValue();
		if (contractType == "COMMERCIAL") {
			me.lookupReference('isWaiveMPCb').hide();
			me.lookupReference('hiddendisplay').show();
		} else {
			me.lookupReference('isWaiveMPCb').show();
			me.lookupReference('hiddendisplay').hide();
		}
	},

	isWaiveMPCheck : function(checkbox, newValue, oldValue, eOpts) {
		var me = this;
		if (newValue) {
			me.lookupReference('isOptionToWaiveMPCb').setValue(true);
			me.lookupReference('isOptionToWaiveMPCb').setDisabled(true);
		} else {
			me.lookupReference('isOptionToWaiveMPCb').setValue(true);
			me.lookupReference('isOptionToWaiveMPCb').setDisabled(false);
		}
	},

	onTrackingKeySetSelect : function(cmb, rec, eOpts) {
		var localIdTrackingKeySet = "";
		if (Helper.getCurrentClientData().clientType != null && Helper.getCurrentClientData().clientType.toUpperCase() == 'VENUE') {
			if (localIdTrackingKeySet != cmb.getValue()) {
				this.setDefaultTrackingKeys();
			}
		}
	},

	setDefaultTrackingKeys : function() {
		var me = this;
		var tk1 = me.lookupReference('tk1');
		var tk2 = me.lookupReference('tk2');
		var tk3 = me.lookupReference('tk3');
		var tk4 = me.lookupReference('tk4');
		var tk5 = me.lookupReference('tk5');
		var tk6 = me.lookupReference('tk6');
		var tk7 = me.lookupReference('tk7');
		var tk8 = me.lookupReference('tk8');
		var tk9 = me.lookupReference('tk9');
		var tk10 = me.lookupReference('tk10');
		tk1.show();
		tk1.setFieldLabel('Tk 1');
		tk2.show();
		tk2.setFieldLabel('Tk 2');
		tk3.show();
		tk3.setFieldLabel('Tk 3');
		tk4.show();
		tk4.setFieldLabel('Tk 4');
		tk5.show();
		tk5.setFieldLabel('Tk 5');
		tk6.show();
		tk6.setFieldLabel('Tk 6');
		tk7.show();
		tk7.setFieldLabel('Tk 7');
		tk8.show();
		tk8.setFieldLabel('Tk 8');
		tk9.show();
		tk9.setFieldLabel('Tk 9');
		tk10.show();
		tk10.setFieldLabel('Tk 10');
	},

	hideTrackingKeys : function() {
		var me = this;
		me.lookupReference('tk1').hide();
		me.lookupReference('tk2').hide();
		me.lookupReference('tk3').hide();
		me.lookupReference('tk4').hide();
		me.lookupReference('tk5').hide();
		me.lookupReference('tk6').hide();
		me.lookupReference('tk7').hide();
		me.lookupReference('tk8').hide();
		me.lookupReference('tk9').hide();
		me.lookupReference('tk10').hide();
	},

	setTrackingKeys : function() {
		var me = this;
		var tk1 = me.lookupReference('tk1');
		var tk2 = me.lookupReference('tk2');
		var tk3 = me.lookupReference('tk3');
		var tk4 = me.lookupReference('tk4');
		var tk5 = me.lookupReference('tk5');
		var tk6 = me.lookupReference('tk6');
		var tk7 = me.lookupReference('tk7');
		var tk8 = me.lookupReference('tk8');
		var tk9 = me.lookupReference('tk9');
		var tk10 = me.lookupReference('tk10');
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		if (trackingKeyRecord.tk1Allow == 1) {
			tk1.show();
			tk1.setFieldLabel(trackingKeyRecord.tk1Name);
		} else {
			tk1.hide();
		}

		if (trackingKeyRecord.tk2Allow == 1) {
			tk2.show();
			tk2.setFieldLabel(trackingKeyRecord.tk2Name);
		} else {
			tk2.hide();
		}

		if (trackingKeyRecord.tk3Allow == 1) {
			tk3.show();
			tk3.setFieldLabel(trackingKeyRecord.tk3Name);
		} else {
			tk3.hide();
		}

		if (trackingKeyRecord.tk4Allow == 1) {
			tk4.show();
			tk4.setFieldLabel(trackingKeyRecord.tk4Name);
		} else {
			tk4.hide();
		}

		if (trackingKeyRecord.tk5Allow == 1) {
			tk5.show();
			tk5.setFieldLabel(trackingKeyRecord.tk5Name);
		} else {
			tk5.hide();
		}

		if (trackingKeyRecord.tk6Allow == 1) {
			tk6.show();
			tk6.setFieldLabel(trackingKeyRecord.tk6Name);
		} else {
			tk6.hide();
		}

		if (trackingKeyRecord.tk7Allow == 1) {
			tk7.show();
			tk7.setFieldLabel(trackingKeyRecord.tk7Name);
		} else {
			tk7.hide();
		}

		if (trackingKeyRecord.tk8Allow == 1) {
			tk8.show();
			tk8.setFieldLabel(trackingKeyRecord.tk8Name);
		} else {
			tk8.hide();
		}

		if (trackingKeyRecord.tk9Allow == 1) {
			tk9.show();
			tk9.setFieldLabel(trackingKeyRecord.tk9Name);
		} else {
			tk9.hide();
		}

		if (trackingKeyRecord.tk10Allow == 1) {
			tk10.show();
			tk10.setFieldLabel(trackingKeyRecord.tk10Name);
		} else {
			tk10.hide();
		}
	},

	setTrackingKeysBasedOnProjectSelect : function() {
		var me = this;
		var trackingKeyRecord = me.lookupReference('trackingKeySetIdCmb').getSelectedRecord().data;
		var tk1 = me.lookupReference('tk1');
		var tk2 = me.lookupReference('tk2');
		var tk3 = me.lookupReference('tk3');
		var tk4 = me.lookupReference('tk4');
		var tk5 = me.lookupReference('tk5');
		var tk6 = me.lookupReference('tk6');
		var tk7 = me.lookupReference('tk7');
		var tk8 = me.lookupReference('tk8');
		var tk9 = me.lookupReference('tk9');
		var tk10 = me.lookupReference('tk10');
		if (trackingKeyRecord.tk1Allow == 1) {
			tk1.show();
			tk1.setFieldLabel(trackingKeyRecord.tk1Name);
		} else {
			tk1.hide();
		}

		if (trackingKeyRecord.tk2Allow == 1) {
			tk2.show();
			tk2.setFieldLabel(trackingKeyRecord.tk2Name);
		} else {
			tk2.hide();
		}

		if (trackingKeyRecord.tk3Allow == 1) {
			tk3.show();
			tk3.setFieldLabel(trackingKeyRecord.tk3Name);
		} else {
			tk3.hide();
		}

		if (trackingKeyRecord.tk4Allow == 1) {
			tk4.show();
			tk4.setFieldLabel(trackingKeyRecord.tk4Name);
		} else {
			tk4.hide();
		}

		if (trackingKeyRecord.tk5Allow == 1) {
			tk5.show();
			tk5.setFieldLabel(trackingKeyRecord.tk5Name);
		} else {
			tk5.hide();
		}

		if (trackingKeyRecord.tk6Allow == 1) {
			tk6.show();
			tk6.setFieldLabel(trackingKeyRecord.tk6Name);
		} else {
			tk6.hide();
		}

		if (trackingKeyRecord.tk7Allow == 1) {
			tk7.show();
			tk7.setFieldLabel(trackingKeyRecord.tk7Name);
		} else {
			tk7.hide();
		}

		if (trackingKeyRecord.tk8Allow == 1) {
			tk8.show();
			tk8.setFieldLabel(trackingKeyRecord.tk8Name);
		} else {
			tk8.hide();
		}

		if (trackingKeyRecord.tk9Allow == 1) {
			tk9.show();
			tk9.setFieldLabel(trackingKeyRecord.tk9Name);
		} else {
			tk9.hide();
		}

		if (trackingKeyRecord.tk10Allow == 1) {
			tk10.show();
			tk10.setFieldLabel(trackingKeyRecord.tk10Name);
		} else {
			tk10.hide();
		}
	},

	setDefaultValue : function() {
		var me = this;
		if (Helper.getCurrentClientData().clientType != null && Helper.getCurrentClientData().clientType.toUpperCase() == 'COMMERCIAL') {
			me.lookupReference('isAllowWalkingMealsCb').setValue(true);
		}

		var isSickTimeAccrualCb = me.lookupReference('isSickTimeAccrualCb');
		var isUseCostcodeMappingCb = me.lookupReference('isUseCostcodeMappingCb');
		var isIgnorePremiumOTCb = me.lookupReference('isIgnorePremiumOTCb');
		if (Helper.getCurrentClientData().isSickTimeAccrual == '1') {
			isSickTimeAccrualCb.setValue(true);
			if (Permission.getIsMasterAdmin()) {
				isSickTimeAccrualCb.show();
			} else {
				isSickTimeAccrualCb.hide();
			}
		} else {
			isSickTimeAccrualCb.hide();
		}

		if (Helper.getCurrentClientData().clientType != null && Helper.getCurrentClientData().clientType.toUpperCase() == 'VENUE') {
			me.lookupReference('defaultMealOutIn').show();
			me.lookupReference('defaultOutInTimes').show();
			me.setTrackingKeys();
		} else {
			me.lookupReference('defaultMealOutIn').hide();
			me.lookupReference('defaultOutInTimes').hide();
			me.hideTrackingKeys();
		}

		if (Helper.getCurrentClientData() != null) {
			if ((!Helper.isClientUser()) && (Helper.getCurrentClientData().useCostcodeMapping == 1)) {
				isUseCostcodeMappingCb.setDisabled(false);
				isUseCostcodeMappingCb.setValue(true);
			} else {
				isUseCostcodeMappingCb.setDisabled(true);
				isUseCostcodeMappingCb.setValue(false);
			}
			if (Helper.getCurrentClientData().ignorePremiumOt == 1) {
				isIgnorePremiumOTCb.setDisabled(true);
				isIgnorePremiumOTCb.setValue(true);
			} else {
				isIgnorePremiumOTCb.setDisabled(false);
				isIgnorePremiumOTCb.setValue(false);
			}
		} else {
			isUseCostcodeMappingCb.setDisabled(true);
			isUseCostcodeMappingCb.setValue(false);
			isIgnorePremiumOTCb.setDisabled(true);
			isIgnorePremiumOTCb.setValue(true);
		}
		if (Helper.getCurrentClientData().isUseNondiscretionaryPaycodes != null && Helper.getCurrentClientData().isUseNondiscretionaryPaycodes == 1) {
			me.lookupReference('isUseNondiscretionaryPaycodes').setValue(true);
		} else {
			me.lookupReference('isUseNondiscretionaryPaycodes').setValue(false);
		}

		if (Helper.getCurrentClientData().isPaySheetPerTimecard != null && Helper.getCurrentClientData().isPaySheetPerTimecard == 1) {
			me.lookupReference('isPaySheetPerTimecard').setValue(true);
			me.lookupReference('isPaySheetPerTimecard').setDisabled(false);
		} else {
			me.lookupReference('isPaySheetPerTimecard').setValue(false);
			me.lookupReference('isPaySheetPerTimecard').setDisabled(true);
		}
	},

	clearFields : function() {
		var me = this;
		if (Helper.getCurrentClientData() != null) {

			me.lookupReference('trackingKeySetIdCmb').setValue(Helper.getCurrentClientData().trackingKeySetId);
			me.lookupReference('projectSpecialRuleCb').setValue(Helper.getCurrentClientData().projectSpecialRuleId);
			me.lookupReference('amDepartmentCmb').setValue(Helper.getCurrentClientData().departmentId);
			me.lookupReference('isSickTimeAccrualCb').setValue(Helper.getCurrentClientData().isSickTimeAccrual);
			me.lookupReference('projectCategoryCmb').setValue(Helper.getCurrentClientData().projectCategoryId);

			var isWaiveMPCb = me.lookupReference('isWaiveMPCb');
			var isOptionToWaiveMPCb = me.lookupReference('isOptionToWaiveMPCb');
			var isIgnorePremiumOTCb = me.lookupReference('isIgnorePremiumOTCb');
			if (Helper.isCommercialClient()) {
				isWaiveMPCb.setValue(false);
			} else {
				isWaiveMPCb.setValue(Helper.getCurrentClientData().waiveMp);
			}

			me.lookupReference('isNoBillingCutOffsCb').setValue(Helper.getCurrentClientData().isNoBillingCutoffs);
			me.lookupReference('reportGroupIdCmb').setValue(Helper.getCurrentClientData().reportGroupId);
			me.lookupReference('diskFormatIdCmb').setValue(Helper.getCurrentClientData().diskFormatId);

			if (Helper.getCurrentClientData().waiveMp == 1) {
				isOptionToWaiveMPCb.setValue(true);
				isOptionToWaiveMPCb.setDisabled(true);
			}

			if (Helper.getCurrentClientData().ignorePremiumOt == 1) {
				isIgnorePremiumOTCb.setValue(true);
				isIgnorePremiumOTCb.setDisabled(true);
			} else {
				isIgnorePremiumOTCb.setValue(false);
				if (!Helper.isClientUser()) {
					isIgnorePremiumOTCb.setDisabled(false);
				}
			}

			me.lookupReference('isUseCostcodeMappingCb').setValue(Helper.getCurrentClientData().useCostcodeMapping);
			var txtStartOfProducersWeek = me.lookupReference('txtStartOfProducersWeek');
			txtStartOfProducersWeek.setValue(Helper.getCurrentClientData().startOfProducersWeek);
			if ((Helper.getCurrentClientData().producersWeekSow == "SUNONLY") || (Helper.getCurrentClientData().producersWeekSow == "MONONLY")) {
				var allowDay = 0;
				if (Helper.getCurrentClientData().producersWeekSow == "MONONLY") {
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
				txtStartOfProducersWeek.setDisabledDays(disabledDays);
			} else {
				txtStartOfProducersWeek.setDisabledDays();
			}
		}
		me.setDefaultValue();

		var txtProjName = me.lookupReference('txtProjectName');
		var txtJobNumber = me.lookupReference('txtJobNumber');
		txtProjName.setReadOnly(false);
		txtJobNumber.setReadOnly(false);

		if (Helper.isClientUser()) {
			var turnOffPMLogonBtn = Ext.ComponentQuery.query('button[text="Turn Off PM Logon"]', me.getView())[0];
			if (turnOffPMLogonBtn != undefined) {
				turnOffPMLogonBtn.show();
				turnOffPMLogonBtn.disable();
			}
		}
		me.prevLocation1 = null;
		me.prevLocation2 = null;
		me.prevLocation3 = null;
		me.prevLocation4 = null;

		me.lookupReference('cmbLocationId1').setReadOnly(false);
		me.lookupReference('cmbZip1').setReadOnly(false);
		me.lookupReference('cmbLocationId2').setReadOnly(false);
		me.lookupReference('cmbZip2').setReadOnly(false);
		me.lookupReference('cmbLocationId3').setReadOnly(false);
		me.lookupReference('cmbZip3').setReadOnly(false);
		me.lookupReference('cmbLocationId4').setReadOnly(false);
		me.lookupReference('cmbZip4').setReadOnly(false);

		me.lookupReference('isOnboardedToIPCP').disable();
		me.lookupReference('isAssessmentType').disable();
		if(!Helper.isInternalUser()){
			me.lookupReference('isTaxIncentiveProject').hide();
		}
		var clientDetails = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord();
		var isClientOnboardedToStudioPlus = clientDetails.get('isOnboardedToStudioPlus');
		var isClientEnabledForAutomation = clientDetails.get('isEnabledForAutomation');
		if(isClientOnboardedToStudioPlus == 1 || isClientEnabledForAutomation == 1){
			me.lookupReference('isOnboardedToStudioPlus').setValue(1);
		}

		me.getIsStandardTimeData(Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().id);
		me.isLineProducerAndMpApproved(Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord().id, Ext.ComponentQuery.query('#headerProjectComboItemId')[0].getValue(),0, 0, false);
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the current form object
			me = this;
			me.currentForm = me.lookupReference('projectsForm');

			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (selectedRecord.get('locationId1') != 0) {
				me.prevLocation1 = {
					locationId1 : selectedRecord.get('locationId1'),
					locationZip1 : selectedRecord.get('locationZip1')
				};
			}
			if (selectedRecord.get('locationId2') != 0) {
				me.prevLocation2 = {
					locationId2 : selectedRecord.get('locationId2'),
					locationZip2 : selectedRecord.get('locationZip2')
				};
			}
			if (selectedRecord.get('locationId3') != 0) {
				me.prevLocation3 = {
					locationId3 : selectedRecord.get('locationId3'),
					locationZip3 : selectedRecord.get('locationZip3')
				};
			}
			if (selectedRecord.get('locationId4') != 0) {
				me.prevLocation4 = {
					locationId4 : selectedRecord.get('locationId4'),
					locationZip4 : selectedRecord.get('locationZip4')
				};
			}
			if (selectedRecord.get('contractTypeId') != 0) {
				me.prevContractType = {
					contractTypeId : selectedRecord.get('contractTypeId')
				};
			}
			if (selectedRecord.get('isPL1InUse') == 1) {
				me.lookupReference('cmbLocationId1').setReadOnly(true);
				me.lookupReference('cmbZip1').setReadOnly(true);
			} else {
				me.lookupReference('cmbLocationId1').setReadOnly(false);
				me.lookupReference('cmbZip1').setReadOnly(false);
			}
			if (selectedRecord.get('isPL2InUse') == 1) {
				me.lookupReference('cmbLocationId2').setReadOnly(true);
				me.lookupReference('cmbZip2').setReadOnly(true);
			} else {
				me.lookupReference('cmbLocationId2').setReadOnly(false);
				me.lookupReference('cmbZip2').setReadOnly(false);
			}
			if (selectedRecord.get('isPL3InUse') == 1) {
				me.lookupReference('cmbLocationId3').setReadOnly(true);
				me.lookupReference('cmbZip3').setReadOnly(true);
			} else {
				me.lookupReference('cmbLocationId3').setReadOnly(false);
				me.lookupReference('cmbZip3').setReadOnly(false);
			}
			if (selectedRecord.get('isPL4InUse') == 1) {
				me.lookupReference('cmbLocationId4').setReadOnly(true);
				me.lookupReference('cmbZip4').setReadOnly(true);
			} else {
				me.lookupReference('cmbLocationId4').setReadOnly(false);
				me.lookupReference('cmbZip4').setReadOnly(false);
			}
			if (selectedRecord.get('source') != null && selectedRecord.get('source') != "") {
				if (selectedRecord.get('source') == 'CapsPayOne') {
					selectedRecord.set('source', 'FPS');
				} else if (selectedRecord.get('source') == 'CapsPay-Ext'){
					selectedRecord.set('source', 'CAPS External');
				} else if (selectedRecord.get('source') == 'CapsPay-Int'){
					selectedRecord.set('source', 'CAPS');
				} else if (selectedRecord.get('source') == 'ETC'){
					selectedRecord.set('source', 'ETC');
				}
				me.lookupReference('source').setValue(selectedRecord.get('source'));
			} else if (selectedRecord.get('source') == null || selectedRecord.get('source') == "") {
				selectedRecord.set('source', '');
				me.lookupReference('source').setValue(selectedRecord.get('source'));
			}
			var sourceField = me.lookupReference('source');
			var value = sourceField.getValue();

			if (sourceField.inputEl) {
				if (value != 'CAPS') {
					sourceField.inputEl.setStyle('color', 'brown');
				} else {
					sourceField.inputEl.setStyle('color', 'black');
				}
			}
			if (selectedRecord.get('isActive') == 'Active') {
				me.lookupReference('isActiveRef').setValue(true);
			} else {
				me.lookupReference('isActiveRef').setValue(false);
			}
			var workZoneRecord = me.getStore('defaultWorkZoneComboList').findExact('workZone', selectedRecord.get('defaultWorkZone'));
			if (workZoneRecord < 0) {
				me.lookupReference('defaultWorkZoneCmb').setValue("");
			}
			if (Helper.getCurrentClientData().clientType != null && Helper.getCurrentClientData().clientType.toUpperCase() == 'VENUE') {
				me.setTrackingKeysBasedOnProjectSelect();
			}
			if (Helper.isClientUser()) {
				var turnOffPMLogonBtn = Ext.ComponentQuery.query('button[text="Turn Off PM Logon"]', me.getView())[0];
				if (turnOffPMLogonBtn != undefined) {
					turnOffPMLogonBtn.show();
					turnOffPMLogonBtn.enable();
				}
			}
			var numOfBatches = 0;
			if (selectedRecord.get('numberOfBatches') != "") {
				numOfBatches = parseInt(selectedRecord.get('numberOfBatches'));
			}
			var txtProjName = me.lookupReference('txtProjectName');
			var txtJobNumber = me.lookupReference('txtJobNumber');
			if ((numOfBatches > 0) && !Permission.isUserAuthorized("ChangeProjectNames", null)) {
				txtProjName.setReadOnly(true);
				txtJobNumber.setReadOnly(true);
			} else {
				txtProjName.setReadOnly(false);
				txtJobNumber.setReadOnly(false);
			}
			var onBoardToStudioPlus = me.lookupReference('isOnboardedToStudioPlus');
			var onBoardToIPCP = me.lookupReference('isOnboardedToIPCP');
			var assessmentType = me.lookupReference('isAssessmentType');
			var clientDetails = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord();
			var isClientOnboardedToStudioPlus = clientDetails.get('isOnboardedToStudioPlus');
			var isClientEnabledForAutomation = clientDetails.get('isEnabledForAutomation');
			var is111LineProducerOtApproved = me.lookupReference('is111LineProducerOtApproved');
			var is111MpApproved = me.lookupReference('is111MpApproved');
			if (selectedRecord.data.isOnboardedToStudioPlus == 1 && !Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('ProjectOnBoardToStudioPlusFlag_RW',null)) {
					onBoardToStudioPlus.disable();
				}else{
					onBoardToStudioPlus.enable();
				}
				if(selectedRecord.data.isWhiteListedInIPCP == 1 || selectedRecord.data.isOnboardedToStudioPlus == 0){
					onBoardToIPCP.disable();
				}else{
					if(selectedRecord.data.isWhiteListedInIPCP == 1 && !Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('ProjectOnBoardToStudioPlusFlag_RW',null)){
						onBoardToIPCP.disable();
					}else{
						onBoardToIPCP.enable();
					}
				}
				if(selectedRecord.data.isOnboardedToStudioPlus == 0 || selectedRecord.data.isWhiteListedInIPCP == 0){
					assessmentType.disable();
				}else{
					if(selectedRecord.data.ipcpAssessmentType != "" && !Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('ProjectOnBoardToStudioPlusFlag_RW',null)){
						assessmentType.disable();
					}else{
						assessmentType.enable();
					}
				}
			if(isClientOnboardedToStudioPlus != 1 && isClientEnabledForAutomation != 1){
				if(selectedRecord.data.isOnboardedToStudioPlus == 1 ){
					onBoardToStudioPlus.disable();
				}
				if(selectedRecord.data.isWhiteListedInIPCP == 1 ){
					onBoardToIPCP.disable();
				}
				if(selectedRecord.data.ipcpAssessmentType != ""){
					assessmentType.disable();
				}

			}else if(isClientOnboardedToStudioPlus == 1 && isClientEnabledForAutomation != 1){
				if(selectedRecord.data.isWhiteListedInIPCP == 1 ){
					onBoardToIPCP.disable();
				}
				if(selectedRecord.data.ipcpAssessmentType != ""){
					assessmentType.disable();
				}
			}
			var segBtn = Ext.ComponentQuery.query('segmentedbutton[reference=projectTimeFormatToggle]')[0];
			if (segBtn) {
				// set the correct pressed item based on API value
				segBtn.setValue(selectedRecord.data.isStandardTime);

				// also update active/inactive styles
				segBtn.items.each(function(item) {
					if (item.value == selectedRecord.data.isStandardTime) {
						item.addCls('seg-btn-active');
						item.removeCls('seg-btn-inactive');
					} else {
						item.addCls('seg-btn-inactive');
						item.removeCls('seg-btn-active');
					}
				});
			}

			me.isLineProducerAndMpApproved(selectedRecord.data.clientId, selectedRecord.data.projectId, selectedRecord.data.is111LineProducerOtApproved, selectedRecord.data.is111MpApproved, true);
			me.loadProjectSpecialRule(selectedRecord.data.clientId, selectedRecord.data.projectId);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(this.currentForm);
		}
	},

	onProjectGridSelect : function() {
		var me = this;
		var selectedRecord = me.lookupReference('projectsGrid').getSelectionModel().getSelection()[0].data;
		var projectName = selectedRecord.projectName;
		var projectId = selectedRecord.projectId;
		var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
		headerProjectCombo.setRawValue(projectName);
		localStorage.setItem('projectId', '0');
		localStorage.setItem('projectName', '');
		// clear the header store combo
		headerController.clearStoreData(false, false, true);
		// add code here on enter button
		headerController.closeProjectTabs();
		Helper.setProjectId(0);
		headerController.refreshProjectList();
	},

	onTurnOffPMLogonBtnClick : function() {
		var me = this;
		var selectedRecord = me.lookupReference('projectsGrid').getSelectionModel().getSelection()[0].data;
		if (selectedRecord != undefined) {
			Ext.Msg.show({
				title : 'Confirm',
				message : 'Are you sure you want to set this Project so that a PM cannot log on?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						Helper.showProgressWin('Copying...', 'Please wait...');
						me.submitAjaxRequest(selectedRecord.projectId);
					} else {
						return;
					}
				}
			});
		}
	},
	submitAjaxRequest : function(paramProjectId) {

		var me = this;
		var paramsObject = {
			projectId : paramProjectId
		};

		Ext.Ajax.request({
			url : 'projectController/turnOffPmLogOn',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				Ext.MessageBox.hide();
				// reload Grid
				me.reloadGrid(me.lookupReference('projectsGrid'), me.lookupReference('projectsForm'));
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

	onboardToStudioPlusChange : function(checkbox, newValue, oldValue, eOpts){
		var me = this;
		var onBoardToStudioPlus = me.lookupReference('isOnboardedToStudioPlus').getValue()? 1 : 0;
		var onBoardToIPCP = me.lookupReference('isOnboardedToIPCP');
		var assessmentType = me.lookupReference('isAssessmentType');
		var clientDetails = Ext.ComponentQuery.query('#headerClientComboItemId')[0].getSelectedRecord();
		var isClientOnboardedToStudioPlus = clientDetails.get('isOnboardedToStudioPlus');
		var isClientEnabledForAutomation = clientDetails.get('isEnabledForAutomation');
		if((onBoardToIPCP.getValue() != 0 || onBoardToIPCP.getValue() != undefined  ) && !(assessmentType.getValue() == "" || assessmentType.getValue() == undefined)){
			if(onBoardToStudioPlus == 1 ){
				if(onBoardToIPCP.getValue()==1 && assessmentType.getValue() != ""){
					onBoardToIPCP.disable();
				}else{
					onBoardToIPCP.enable();
				}
				if( onBoardToIPCP.getValue()==1 && !(assessmentType.getValue() == "" || assessmentType.getValue() == undefined) && !Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('ProjectOnBoardToStudioPlusFlag_RW',null)){
					assessmentType.disable();
				}else{
					if(isClientEnabledForAutomation ==1){
						assessmentType.enable();
					}else{
						assessmentType.disable();
					}

				}
			}else{
				onBoardToIPCP.disable();
				assessmentType.disable();
			}
		}else{
			if(onBoardToStudioPlus == 1 ){

					if(onBoardToIPCP.getValue() == 1 && !(assessmentType.getValue() == "" || assessmentType.getValue() == undefined)
						&& !Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('ProjectOnBoardToStudioPlusFlag_RW',null)){
						onBoardToIPCP.disable();
						assessmentType.disable();
					}else{
						onBoardToIPCP.enable();
						assessmentType.enable();
					}

			}else {
				onBoardToIPCP.disable();
				assessmentType.disable();
			}
		}
	},
	onboardToIPCPChange : function(checkbox, newValue, oldValue, eOpts){
		var me = this;
		var onBoardToIPCP = me.lookupReference('isOnboardedToIPCP').getValue()? 1 : 0;
		var assessmentType = me.lookupReference('isAssessmentType');
		if(onBoardToIPCP == 1){
			if(!(assessmentType.getValue() == "" || assessmentType.getValue() == undefined )&& !Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('ProjectOnBoardToStudioPlusFlag_RW',null)){
				assessmentType.disable();
			}else{
				assessmentType.enable();
			}
		}else{
			assessmentType.disable();
		}
	},
	createOrUpdateProjectFMSOrgDetails: function(projectId) {
		var paramsObject = {
			projectId: projectId
		};
		Ext.Ajax.request({
			url: 'projectController/createOrUpdateProjectFMSOrg',
			timeout: 90000, // 90 seconds
			method: 'POST',
			params: paramsObject,
			async: true,
			headers: {
				"Accept": "application/json"
			}
		});
	},

	loadProjectSpecialRule: function(clientId, projectId) {
		var me = this;
		me.lookupReference('projectSpecialRuleCb').getStore().removeAll();
		if(Ext.isEmpty(clientId) && Ext.isEmpty(projectId)) {
			return;
		}
		var projectSpecialRule = me.getStore('specialRuleList');
		projectSpecialRule.getProxy().setExtraParams({
			'clientId' : clientId,
			'projectId' : projectId
		});
		projectSpecialRule.load();
	},

	onTaxFrequencysSelect : function() {
		var me = this;
		var taxFrequency = me.lookupReference('taxFrequencyCombo').getValue();
		// show the warning
		Ext.Msg.show({
			title : 'Info',
			msg :  'Do you want to update all existing timecards that have not been Invoiced?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn == 'yes') {
					me.isUpdateTimecardsTaxFrequency = true;
				}
			}
		});
	},

	updateTaxFrequenciesForTimecardsAndBatches : function(taxFrequency, projectId) {
		var me = this;
		var paramsObject = {
			projectId: projectId,
			taxFrequency: taxFrequency
		}
		Ext.Ajax.request({
			url: 'projectController/updateTaxFrequenciesForTimecardsAndBatches',
			method: 'POST',
			timeout : 360000,
			params : paramsObject,
			success: function (response) {
				var taxFrequency = response.responseText;
				me.lookupReference('taxFrequencyCombo').setValue(taxFrequency);
			}
		});
	},

	getIsStandardTimeData : function(clientId) {
		var me = this;
		var paramsObject = {
			clientId : clientId
		};

		Ext.Ajax.request({
			url : 'projectController/getIsStandardTimeData',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
				var segBtn = Ext.ComponentQuery.query('segmentedbutton[reference=projectTimeFormatToggle]')[0];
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
					me.lookupReference('projectTimeFormatToggle').enable();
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

	isLineProducerAndMpApproved : function(clientId, projectId, is111LineProducerOtApproved, is111MpApproved, fromOnGridSelected) {
		var me = this;
		if (projectId == null) {
			projectId = 0;
		}
		var paramsObject = {
			clientId : clientId,
			projectId : projectId
		};

		Ext.Ajax.request({
			url : 'projectController/isLineProducerAndMpApproved',
			timeout : 360000,
			method : 'POST',
			params : paramsObject,
			success : function(response) {
                try {
                    var data = Ext.decode(response.responseText);
					if (fromOnGridSelected) {
						if (data.otruleIs111LineProducerOtApproved == 1) {
							me.lookupReference('is111LineProducerOtApproved').show();
							me.lookupReference('is111LineProducerOtApproved').setValue(is111LineProducerOtApproved);
						} else {
							if (is111LineProducerOtApproved == 1) {
								me.lookupReference('is111LineProducerOtApproved').show();
								me.lookupReference('is111LineProducerOtApproved').setValue(is111LineProducerOtApproved);
							} else {
								me.lookupReference('is111LineProducerOtApproved').hide();
							}
						}

						if (data.mpruleIs111MpApproved == 1) {
							me.lookupReference('is111MpApproved').show();
							me.lookupReference('is111MpApproved').setValue(is111MpApproved);
						} else {
							if (is111MpApproved == 1) {
								me.lookupReference('is111MpApproved').show();
								me.lookupReference('is111MpApproved').setValue(is111MpApproved);
							} else {
								me.lookupReference('is111MpApproved').hide();
							}
						}
					} else {
						if (data.otruleIs111LineProducerOtApproved == 1) {
							me.lookupReference('is111LineProducerOtApproved').show();
							me.lookupReference('is111LineProducerOtApproved').setValue(data.clIs111LineProducerOtApproved);
						} else {
							if (data.clIs111LineProducerOtApproved == 1) {
								me.lookupReference('is111LineProducerOtApproved').show();
								me.lookupReference('is111LineProducerOtApproved').setValue(data.clIs111LineProducerOtApproved);
							} else {
								me.lookupReference('is111LineProducerOtApproved').hide();
							}
						}

						if (data.mpruleIs111MpApproved == 1) {
							me.lookupReference('is111MpApproved').show();
							me.lookupReference('is111MpApproved').setValue(data.clIs111MpApproved);
						} else {
							if (data.clIs111MpApproved == 1) {
								me.lookupReference('is111MpApproved').show();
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
