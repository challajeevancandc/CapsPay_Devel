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
		if (Helper.isClientUser()) {
			me.lookupReference('projectForm2').setVisible(false);

			me.lookupReference('cmbGarnishmentWorkWeek').hide();
			me.lookupReference('txtCreditTerms').hide();
			me.lookupReference('creditTermsHiddenDsp').show();
			var deleteBtn = Ext.ComponentQuery.query('button[text="Delete"]', me.getView())[0];
			if (deleteBtn != undefined) {
				deleteBtn.hide();
			}
			if (turnOffPMLogonBtn != undefined) {
				turnOffPMLogonBtn.show();
				turnOffPMLogonBtn.disable();
			}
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
	},

	onProjectLocation1Select : function(cmb, record, eOpts) {
		var me = this;
		var msg = 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information.';
		if (me.lookupReference('cmbLocationId1').getRawValue().length > 0 && (me.lookupReference('cmbLocationId1').getRawValue() == 'Georgia' || me.lookupReference('cmbLocationId1').getRawValue() == 'Louisiana')) {
			Helper.showMessage('Warning', msg, null, Ext.MessageBox.ALERT);
		}
	},

	onProjectLocation2Select : function(cmb, record, eOpts) {
		var me = this;
		var msg = 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information.';
		if (me.lookupReference('cmbLocationId2').getRawValue().length > 0 && (me.lookupReference('cmbLocationId2').getRawValue() == 'Georgia' || me.lookupReference('cmbLocationId2').getRawValue() == 'Louisiana')) {
			Helper.showMessage('Warning', msg, null, Ext.MessageBox.ALERT);
		}
	},

	onProjectLocation3Select : function(cmb, record, eOpts) {
		var me = this;
		var msg = 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information.';
		if (me.lookupReference('cmbLocationId3').getRawValue().length > 0 && (me.lookupReference('cmbLocationId3').getRawValue() == 'Georgia' || me.lookupReference('cmbLocationId3').getRawValue() == 'Louisiana')) {
			Helper.showMessage('Warning', msg, null, Ext.MessageBox.ALERT);
		}
	},

	onProjectLocation4Select : function(cmb, record, eOpts) {
		var me = this;
		var msg = 'You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information.';
		if (me.lookupReference('cmbLocationId4').getRawValue().length > 0 && (me.lookupReference('cmbLocationId4').getRawValue() == 'Georgia' || me.lookupReference('cmbLocationId4').getRawValue() == 'Louisiana')) {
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
		formFieldValues.userIdPrefix = userIdPrefix;
		formFieldValues.isExternalUser = Helper.isClientUser() ? 1 : 0; // if External user then mail will send
		// Project Location 1 record
		if (me.lookupReference('cmbLocationId1').getSelectedRecord()) {
			formFieldValues.locationState1 = me.lookupReference('cmbLocationId1').getSelectedRecord().get('state');
			formFieldValues.locationGeocode1 = me.lookupReference('cmbLocationId1').getSelectedRecord().get('geocode');
			formFieldValues.locationCountry1 = me.lookupReference('cmbLocationId1').getSelectedRecord().get('country');
		}
		// Project Location 2 record
		if (me.lookupReference('cmbLocationId2').getSelectedRecord()) {
			formFieldValues.locationState2 = me.lookupReference('cmbLocationId2').getSelectedRecord().get('state');
			formFieldValues.locationGeocode2 = me.lookupReference('cmbLocationId2').getSelectedRecord().get('geocode');
			formFieldValues.locationCountry2 = me.lookupReference('cmbLocationId2').getSelectedRecord().get('country');
		}
		// Project Location 3 record
		if (me.lookupReference('cmbLocationId3').getSelectedRecord()) {
			formFieldValues.locationState3 = me.lookupReference('cmbLocationId3').getSelectedRecord().get('state');
			formFieldValues.locationGeocode3 = me.lookupReference('cmbLocationId3').getSelectedRecord().get('geocode');
			formFieldValues.locationCountry3 = me.lookupReference('cmbLocationId3').getSelectedRecord().get('country');
		}
		// Project Location 4 record
		if (me.lookupReference('cmbLocationId4').getSelectedRecord()) {
			formFieldValues.locationState4 = me.lookupReference('cmbLocationId4').getSelectedRecord().get('state');
			formFieldValues.locationGeocode4 = me.lookupReference('cmbLocationId4').getSelectedRecord().get('geocode');
			formFieldValues.locationCountry4 = me.lookupReference('cmbLocationId4').getSelectedRecord().get('country');
		}
		if (me.currentForm.isValid() && me.isValidate()) {
			if (formFieldValues.projectId != null && formFieldValues.projectId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false, true);
			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false, true, false);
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
			// me.showProgressWindow('Updating, please wait...', 'Updating...');
		} else {
			// Showing the progress bar
			// me.showProgressWindow('Saving, please wait...', 'Saving...');
		}
		// code to save record(create/update operation)
		me.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues, isGridListRefresh, isNew);
	},

	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh, isNew) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Ext.Ajax.setTimeout(360000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 360000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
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
									// me.lookupReference(me.getView().gridReference).reload();
									var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
									var projectHeaderCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
									headerController.clearStoreData(false, true, true);
									Helper.removeDependentTabItem('isProjectHeaderDependent');
									headerController.getAllProjectComboList(record.clientId, 0);
									// projectId = selectedRecord.projectId;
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
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('projectsForm'));
		me.clearFields();
		me.hideTrackingKeys();
	},

	// Deleting the form
	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('projectsForm');
		me.currentGrid = me.lookupReference('projectsGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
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
		/* me.reloadGrid(me.lookupReference('projectsGrid'), me.lookupReference('projectsForm')); */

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
		me.lookupReference('projectSpecialRuleCb').getStore().load();
		me.lookupReference('reportGroupIdCmb').getStore().load();
		me.lookupReference('clientBillingContactCmb').getStore().load();
		me.lookupReference('diskFormatIdCmb').getStore().load();
		me.lookupReference('txtCreditTerms').getStore().load();
		me.lookupReference('wcGroupCmb').getStore().load();
		me.lookupReference('clientProductionJobNumberCmb').getStore().load();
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

		if ((plocation1.getRawValue().length > 0) && (plZip1.getValue() == null)) {
			Helper.showMessage('Error', 'You must enter a zip code for each Project Location', null, Ext.MessageBox.ERROR);
			plZip1.focus();
			return false;
		}
		if ((plocation2.getRawValue().length > 0) && (plZip2.getValue() == null)) {
			Helper.showMessage('Error', 'You must enter a zip code for each Project Location', null, Ext.MessageBox.ERROR);
			plZip2.focus();
			return false;
		}
		if ((plocation3.getRawValue().length > 0) && (plZip3.getValue() == null)) {
			Helper.showMessage('Error', 'You must enter a zip code for each Project Location', null, Ext.MessageBox.ERROR);
			plZip3.focus();
			return false;
		}
		if ((plocation4.getRawValue().length > 0) && (plZip4.getValue() == null)) {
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
		return true;
	},

	onProjectTypeSelect : function(cmb, record, eOpts) {
		var me = this;
		if (!Helper.isClientUser()) {
			// me.lookupReference('defaultWorkZoneCmb').setValue(cmb.getValue());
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
		me.lookupReference('tk1').show();
		me.lookupReference('tk1').setFieldLabel('Tk 1');
		me.lookupReference('tk2').show();
		me.lookupReference('tk2').setFieldLabel('Tk 2');
		me.lookupReference('tk3').show();
		me.lookupReference('tk3').setFieldLabel('Tk 3');
		me.lookupReference('tk4').show();
		me.lookupReference('tk4').setFieldLabel('Tk 4');
		me.lookupReference('tk5').show();
		me.lookupReference('tk5').setFieldLabel('Tk 5');
		me.lookupReference('tk6').show();
		me.lookupReference('tk6').setFieldLabel('Tk 6');
		me.lookupReference('tk7').show();
		me.lookupReference('tk7').setFieldLabel('Tk 7');
		me.lookupReference('tk8').show();
		me.lookupReference('tk8').setFieldLabel('Tk 8');
		me.lookupReference('tk9').show();
		me.lookupReference('tk9').setFieldLabel('Tk 9');
		me.lookupReference('tk10').show();
		me.lookupReference('tk10').setFieldLabel('Tk 10');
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
		var trackingKeyRecord = Helper.getCurrentTrackingKeyData();
		if (trackingKeyRecord.tk1Allow == 1) {
			me.lookupReference('tk1').show();
			me.lookupReference('tk1').setFieldLabel(trackingKeyRecord.tk1Name);
		} else {
			me.lookupReference('tk1').hide();
		}

		if (trackingKeyRecord.tk2Allow == 1) {
			me.lookupReference('tk2').show();
			me.lookupReference('tk2').setFieldLabel(trackingKeyRecord.tk2Name);
		} else {
			me.lookupReference('tk2').hide();
		}

		if (trackingKeyRecord.tk3Allow == 1) {
			me.lookupReference('tk3').show();
			me.lookupReference('tk3').setFieldLabel(trackingKeyRecord.tk3Name);
		} else {
			me.lookupReference('tk3').hide();
		}

		if (trackingKeyRecord.tk4Allow == 1) {
			me.lookupReference('tk4').show();
			me.lookupReference('tk4').setFieldLabel(trackingKeyRecord.tk4Name);
		} else {
			me.lookupReference('tk4').hide();
		}

		if (trackingKeyRecord.tk5Allow == 1) {
			me.lookupReference('tk5').show();
			me.lookupReference('tk5').setFieldLabel(trackingKeyRecord.tk5Name);
		} else {
			me.lookupReference('tk5').hide();
		}

		if (trackingKeyRecord.tk6Allow == 1) {
			me.lookupReference('tk6').show();
			me.lookupReference('tk6').setFieldLabel(trackingKeyRecord.tk6Name);
		} else {
			me.lookupReference('tk6').hide();
		}

		if (trackingKeyRecord.tk7Allow == 1) {
			me.lookupReference('tk7').show();
			me.lookupReference('tk7').setFieldLabel(trackingKeyRecord.tk7Name);
		} else {
			me.lookupReference('tk7').hide();
		}

		if (trackingKeyRecord.tk8Allow == 1) {
			me.lookupReference('tk8').show();
			me.lookupReference('tk8').setFieldLabel(trackingKeyRecord.tk8Name);
		} else {
			me.lookupReference('tk8').hide();
		}

		if (trackingKeyRecord.tk9Allow == 1) {
			me.lookupReference('tk9').show();
			me.lookupReference('tk9').setFieldLabel(trackingKeyRecord.tk9Name);
		} else {
			me.lookupReference('tk9').hide();
		}

		if (trackingKeyRecord.tk10Allow == 1) {
			me.lookupReference('tk10').show();
			me.lookupReference('tk10').setFieldLabel(trackingKeyRecord.tk10Name);
		} else {
			me.lookupReference('tk10').hide();
		}
	},

	setTrackingKeysBasedOnProjectSelect : function() {
		var me = this;
		var trackingKeyRecord = me.lookupReference('trackingKeySetIdCmb').getSelectedRecord().data;
		if (trackingKeyRecord.tk1Allow == 1) {
			me.lookupReference('tk1').show();
			me.lookupReference('tk1').setFieldLabel(trackingKeyRecord.tk1Name);
		} else {
			me.lookupReference('tk1').hide();
		}

		if (trackingKeyRecord.tk2Allow == 1) {
			me.lookupReference('tk2').show();
			me.lookupReference('tk2').setFieldLabel(trackingKeyRecord.tk2Name);
		} else {
			me.lookupReference('tk2').hide();
		}

		if (trackingKeyRecord.tk3Allow == 1) {
			me.lookupReference('tk3').show();
			me.lookupReference('tk3').setFieldLabel(trackingKeyRecord.tk3Name);
		} else {
			me.lookupReference('tk3').hide();
		}

		if (trackingKeyRecord.tk4Allow == 1) {
			me.lookupReference('tk4').show();
			me.lookupReference('tk4').setFieldLabel(trackingKeyRecord.tk4Name);
		} else {
			me.lookupReference('tk4').hide();
		}

		if (trackingKeyRecord.tk5Allow == 1) {
			me.lookupReference('tk5').show();
			me.lookupReference('tk5').setFieldLabel(trackingKeyRecord.tk5Name);
		} else {
			me.lookupReference('tk5').hide();
		}

		if (trackingKeyRecord.tk6Allow == 1) {
			me.lookupReference('tk6').show();
			me.lookupReference('tk6').setFieldLabel(trackingKeyRecord.tk6Name);
		} else {
			me.lookupReference('tk6').hide();
		}

		if (trackingKeyRecord.tk7Allow == 1) {
			me.lookupReference('tk7').show();
			me.lookupReference('tk7').setFieldLabel(trackingKeyRecord.tk7Name);
		} else {
			me.lookupReference('tk7').hide();
		}

		if (trackingKeyRecord.tk8Allow == 1) {
			me.lookupReference('tk8').show();
			me.lookupReference('tk8').setFieldLabel(trackingKeyRecord.tk8Name);
		} else {
			me.lookupReference('tk8').hide();
		}

		if (trackingKeyRecord.tk9Allow == 1) {
			me.lookupReference('tk9').show();
			me.lookupReference('tk9').setFieldLabel(trackingKeyRecord.tk9Name);
		} else {
			me.lookupReference('tk9').hide();
		}

		if (trackingKeyRecord.tk10Allow == 1) {
			me.lookupReference('tk10').show();
			me.lookupReference('tk10').setFieldLabel(trackingKeyRecord.tk10Name);
		} else {
			me.lookupReference('tk10').hide();
		}
	},

	setDefaultValue : function() {
		var me = this;
		if (Helper.getCurrentClientData().clientType != null && Helper.getCurrentClientData().clientType.toUpperCase() == 'COMMERCIAL') {
			me.lookupReference('isAllowWalkingMealsCb').setValue(true);
		}

		if (Helper.getCurrentClientData().isSickTimeAccrual == '1') {
			me.lookupReference('isSickTimeAccrualCb').setValue(true);
			if (Permission.getIsMasterAdmin()) {
				me.lookupReference('isSickTimeAccrualCb').show();
			} else {
				me.lookupReference('isSickTimeAccrualCb').hide();
			}
		} else {
			me.lookupReference('isSickTimeAccrualCb').hide();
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
				me.lookupReference('isUseCostcodeMappingCb').setDisabled(false);
				me.lookupReference('isUseCostcodeMappingCb').setValue(true);
			} else {
				me.lookupReference('isUseCostcodeMappingCb').setDisabled(true);
				me.lookupReference('isUseCostcodeMappingCb').setValue(false);
			}
			if (Helper.getCurrentClientData().ignorePremiumOt == 1) {
				me.lookupReference('isIgnorePremiumOTCb').setDisabled(true);
				me.lookupReference('isIgnorePremiumOTCb').setValue(true);
			} else {
				me.lookupReference('isIgnorePremiumOTCb').setDisabled(false);
				me.lookupReference('isIgnorePremiumOTCb').setValue(false);
			}
		} else {
			me.lookupReference('isUseCostcodeMappingCb').setDisabled(true);
			me.lookupReference('isUseCostcodeMappingCb').setValue(false);

			me.lookupReference('isIgnorePremiumOTCb').setDisabled(true);
			me.lookupReference('isIgnorePremiumOTCb').setValue(true);
		}
	},

	clearFields : function() {
		var me = this;
		if (Helper.getCurrentClientData() != null) {

			me.lookupReference('trackingKeySetIdCmb').setValue(Helper.getCurrentClientData().trackingKeySetId);
			// me.lookupReference('trackingKeySetIdCmb').setValue(Helper.getCurrentClientData().wcompTypeCode);
			me.lookupReference('projectSpecialRuleCb').setValue(Helper.getCurrentClientData().projectSpecialRuleId);
			me.lookupReference('amDepartmentCmb').setValue(Helper.getCurrentClientData().departmentId);
			me.lookupReference('isSickTimeAccrualCb').setValue(Helper.getCurrentClientData().isSickTimeAccrual);

			if (Helper.isCommercialClient()) {
				me.lookupReference('isWaiveMPCb').setValue(false);
			} else {
				me.lookupReference('isWaiveMPCb').setValue(Helper.getCurrentClientData().waiveMp);
			}

			me.lookupReference('isNoBillingCutOffsCb').setValue(Helper.getCurrentClientData().isNoBillingCutoffs);
			me.lookupReference('reportGroupIdCmb').setValue(Helper.getCurrentClientData().reportGroupId);
			me.lookupReference('diskFormatIdCmb').setValue(Helper.getCurrentClientData().diskFormatId);

			if (Helper.getCurrentClientData().waiveMp == 1) {
				me.lookupReference('isOptionToWaiveMPCb').setValue(true);
				me.lookupReference('isOptionToWaiveMPCb').setDisabled(true);
			}

			if (Helper.getCurrentClientData().ignorePremiumOt == 1) {
				me.lookupReference('isIgnorePremiumOTCb').setValue(true);
				me.lookupReference('isIgnorePremiumOTCb').setDisabled(true);
			} else {
				me.lookupReference('isIgnorePremiumOTCb').setValue(false);
				if (!Helper.isClientUser()) {
					me.lookupReference('isIgnorePremiumOTCb').setDisabled(false);
				}
			}

			me.lookupReference('isUseCostcodeMappingCb').setValue(Helper.getCurrentClientData().useCostcodeMapping);

			me.lookupReference('txtStartOfProducersWeek').setValue(Helper.getCurrentClientData().startOfProducersWeek);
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
				me.lookupReference('txtStartOfProducersWeek').setDisabledDays(disabledDays);
			} else {
				me.lookupReference('txtStartOfProducersWeek').setDisabledDays();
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
	},

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			// Getting the current form object
			me = this;
			me.currentForm = me.lookupReference('projectsForm');
			
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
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
			if ((numOfBatches > 0) && !Helper.isUserHasRole('ChangeProjectNames')) {
				txtProjName.setReadOnly(true);
				txtJobNumber.setReadOnly(true);
			} else {
				txtProjName.setReadOnly(false);
				txtJobNumber.setReadOnly(false);
			}
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(this.currentForm);
		}
	},

	onProjectGridSelect : function() {
		var me = this;
		var headerProjectCombo = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var selectedRecord = me.lookupReference('projectsGrid').getSelectionModel().getSelection()[0].data;
		var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
		projectId = selectedRecord.projectId;
		headerProjectCombo.setValue(projectId);
		localStorage.setItem('projectId', projectId);
		headerController.onProjectSelect();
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
	submitAjaxRequest : function (paramProjectId) {
		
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
					Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
		
	}
});
