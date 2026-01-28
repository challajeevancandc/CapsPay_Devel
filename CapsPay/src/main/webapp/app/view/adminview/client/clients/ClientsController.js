/*
 * Client - clients viewcontroller
 * @author kshahu
 * */
Ext.define('CapsPay.view.adminview.client.clients.ClientsController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.client-clients-viewctrl',
	mixins : ['CapsPay.util.CommonToolbarFunction'],

	initViewModel : function(viewModel) {
		var me = this;
		var clientListStore = this.getStore('clientList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientBillingPoolComboStore = this.getStore('clientBillingPoolComboList');
		var costGroupComboStore = this.getStore('costGroupComboList');
		var clientParentComboStore = this.getStore('clientParentComboList');
		var ccProdNumberStore = this.getStore('ccProdNumberList');
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];

		// Populate client list in grid
		clientListStore.getProxy().setExtraParams({
			'clientId' : clientCmb.getValue(),
			'eorId' : eorCmb.getValue()
		});
		clientListStore.load();

		// populate client billing pool combo list
		clientBillingPoolComboStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
		});
		clientBillingPoolComboStore.load();

		// populate cost group combo list
		costGroupComboStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
		});
		costGroupComboStore.load();

		// populate client combo list
		clientParentComboStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
		});
		clientParentComboStore.load();

		ccProdNumberStore.getProxy().setExtraParams({
			'clientId' : '',
			'ccProdCo' : ''
		});
		clientParentComboStore.load();
		
		// code to show hide sick time accrual field
		if (Permission.getIsMasterAdmin()) {
			me.lookupReference('sickTimeAccrualField').show();
			me.lookupReference('isAutoSendInvoice').show();
			me.lookupReference('autoInvoiceReportGroupId').show();
			me.lookupReference('autoInvoiceReportGroupId').disable();
		} else {
			me.lookupReference('sickTimeAccrualField').hide();
			me.lookupReference('isAutoSendInvoice').hide();
			me.lookupReference('autoInvoiceReportGroupId').hide();
		}
		Helper.isUserHasRole("Admin")?me.lookupReference('isUseNondiscretionaryPaycodes').show():me.lookupReference('isUseNondiscretionaryPaycodes').disable();
	},

	onClientGridSelected : function() {
		var me = this;
		var selectedRecord = me.lookupReference('clientsGrid').getSelectionModel().getSelection()[0].data;
		var clientName = selectedRecord.clientName;
		var clientId = selectedRecord.clientId;
		var headerClientCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
		headerClientCombo.setRawValue(clientName);
		localStorage.setItem('clientId', '0');
		localStorage.setItem('clientName', '');
		// clear the header store combo
		headerController.clearStoreData(false, true, true);
		// add code here on enter button
		headerController.closeClientTabs();
		Helper.setClientId(0);
		headerController.refreshClientList();
	},

	// On Grid Data selection populate detail form
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			// Getting the current form object
			me.currentForm = me.lookupReference('clientsForm');
			var eorCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
			if (!Ext.isEmpty(selectedRecord.get('trainingTrustLimitMetList'))) {
				selectedRecord.data.trainingTrustLimitMet = selectedRecord.get('trainingTrustLimitMetList').split(",");
			} else {
				selectedRecord.data.trainingTrustLimitMet = null;
			}
			if (selectedRecord.get('clientParentId') > 0) {
				me.getClientList(eorCombo.getValue(), '', selectedRecord.get('clientParentId'), true, selectedRecord);
			} else {
				// populate client combo list
				me.loadDefaultClientParentList();
				me.currentForm.loadRecord(selectedRecord);
			}
			var segBtn = Ext.ComponentQuery.query('segmentedbutton[reference=clientTimeFormatToggle]')[0];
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
			if (!Permission.isUserAuthorized("ClClient_ProdCo_Update",null)) {
				me.lookupReference('ccProdCoCombo').disable();
			}
			
			// load record in form
			// me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			if(selectedRecord.data.payPeriodSOW == '' || selectedRecord.data.payPeriodSOW == null){
				me.lookupReference('payPeriodSOWCombo').setValue('Weekly');
			}

			if(selectedRecord.data.contractCount > 0) {
				me.lookupReference('projectSpecialRuleCmb').enable();
				var projectSpecialRuleCmbStore = this.getStore('projectSpecialRuleComboList');
				projectSpecialRuleCmbStore.getProxy().setExtraParams({
					'clientId' : selectedRecord.data.clientId
				});
				projectSpecialRuleCmbStore.load();
			}
			if (selectedRecord.data.oTRuleIs111LineProducerOtApproved == 0) {
				if (selectedRecord.data.is111LineProducerOtApproved == 1) {
					me.lookupReference('is111LineProducerOtApproved').show();
					me.lookupReference('is111LineProducerOtApproved').setValue(selectedRecord.data.is111LineProducerOtApproved);
				} else {
					me.lookupReference('is111LineProducerOtApproved').setValue(0);
					me.lookupReference('is111LineProducerOtApproved').hide();
				}
			} else {
				me.lookupReference('is111LineProducerOtApproved').show();
				me.lookupReference('is111LineProducerOtApproved').setValue(selectedRecord.data.is111LineProducerOtApproved);
			}

			if (selectedRecord.data.mPRuleIs111MpApproved == 0) {
				if (selectedRecord.data.is111MpApproved == 1) {
					me.lookupReference('is111MpApproved').show();
					me.lookupReference('is111MpApproved').setValue(selectedRecord.data.is111MpApproved);
				} else {
					me.lookupReference('is111MpApproved').setValue(0);
					me.lookupReference('is111MpApproved').hide();
				}
			} else {
				me.lookupReference('is111MpApproved').show();
				me.lookupReference('is111MpApproved').setValue(selectedRecord.data.is111MpApproved);
			}
		}
	},
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		var clientListStore = this.getStore('clientList');
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		// me.lookupReference('clientsGrid').getStore().clearFilter();
		clientListStore.getProxy().setExtraParams({
			'clientId' : null,
			'eorId' : eorCmb.getValue()
		});
		// clientListStore.load();
		// me.resetFormFields(me.lookupReference('clientsForm'));
		me.reloadGrid(me.lookupReference('clientsGrid'), me.lookupReference('clientsForm'));
		me.lookupReference('ccProdCoCombo').enable();
		me.loadDefaultClientParentList();
		me.clearProjectSpecialRuleCmb();
	},
	loadDefaultClientParentList : function() {
		var me = this;
		// populate client combo list
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientParentComboStore = me.getStore('clientParentComboList');
		clientParentComboStore.getProxy().setExtraParams({
			'eorId' : eorCmb.getValue()
		});
		clientParentComboStore.load();
	},
	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('clientsForm'));
		me.loadDefaultClientParentList();
		me.lookupReference('payPeriodSOWCombo').setValue('Weekly');
		me.clearProjectSpecialRuleCmb();
		me.lookupReference('is111MpApproved').hide();
		me.lookupReference('is111LineProducerOtApproved').hide();
	},
	onClienTypeSelect : function(cmb, rec, eOpts) {
		var me = this;
		var clientType = me.lookupReference('clientTypeCmb').getRawValue();
		/*
		 * if ((clientType != null) && (clientType == 'VENUE')) { me.lookupReference('cbIsUseShowMaint').enable(); } else { me.lookupReference('cbIsUseShowMaint').disable(); me.lookupReference('cbIsUseShowMaint').setValue(false); }
		 */

		if ((clientType != null) && (clientType == 'COMMERCIAL')) {
			me.lookupReference('cbWaiveMp').hide();
		} else {
			me.lookupReference('cbWaiveMp').show();
		}
	},

	onProdCoNumberSelect : function(combo) {
		var me = this;
		if (combo.getSelectedRecord() != null) {
			me.lookupReference('prodCoNameField').setValue(combo.getSelectedRecord().get('productionCompanyName'));
			me.lookupReference('producerNumberField').setValue(combo.getSelectedRecord().get('producerNumber'));
			me.lookupReference('producerNameField').setValue(combo.getSelectedRecord().get('producerName'));
			me.lookupReference('majorClientNumberField').setValue(combo.getSelectedRecord().get('majorClientNumber'));
			me.lookupReference('majorClientNameField').setValue(combo.getSelectedRecord().get('majorClientName'));
			me.lookupReference('orgTypeField').setValue(combo.getSelectedRecord().get('orgType'));
			me.lookupReference('companyIdField').setValue(combo.getSelectedRecord().get('companyId'));
		}
	},
	
	onClientEnter : function(field, e) {
		if (e.getKey() == e.ENTER) {
			Helper.setClientId(0);
			this.refreshClientList();
		}
	},

	refreshClientList : function() {
		var me = this;
		var eorCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var clientCombo = me.lookupReference('clientParentCombo');
		if (Helper.getClientId() > 0) {
			// if user locked to one client, don't fetch data
			var clientStore = this.getStore('clientParentComboList');

			// search for client name in existing store data if not find then make remote method call to feth client list
			var recordIndex = clientStore.findExact('clientName', clientCombo.getRawValue(), 0, true, false, false);
			if (recordIndex >= 0) {
				clientStore.sort('clientName', 'Asc');
				var record = clientStore.getAt(recordIndex);
				clientCombo.setValue(record.get('clientId'));
			} else {
				me.getClientList(eorCombo.getValue(), '', 0, false, null);
			}
		} else {
			if (Helper.getEorId() > 0) {
				me.getClientList(eorCombo.getValue(), clientCombo.getRawValue(), 0, false, null);
			}
		}
	},

	getClientList : function(eorId, clientName, clientId, isParentClient, selectedRecord) {
		var me = this;
		var clientStore = me.getStore('clientParentComboList');
		clientStore.getProxy().setExtraParams({
			'eorId' : eorId,
			'clientId' : clientId,
			'clientName' : clientName
		});
		clientStore.load(function(records, operation, success) {
			if (success) {
				if (isParentClient) {
					me.lookupReference('clientsForm').loadRecord(selectedRecord);
				}
			}

		});
	},
	onClientNameEnter : function(field, e) {
		var me = this;
		// Setting the useridprefix
		me.setUserIdPrefix();
	},
	onAllowExternalUseChange : function(field) {
		if (field.getValue()) {
			var me = this;
			// Setting the useridprefix
			me.setUserIdPrefix();
		}
	},
	setUserIdPrefix : function() {
		var me = this;
		var clientName = me.lookupReference('txtClientName').getValue();
		var userIdPrefix = me.lookupReference('txtUserIdPrefix');
		if ((userIdPrefix.getValue().length < 1) && (clientName.length > 0)) {
			var prefix = clientName.replace(/\s/g, "").toLowerCase();
			prefix = prefix.replace(".", "");
			prefix = prefix.replace("@", "");
			prefix = prefix.replace("-", "");
			prefix = prefix.replace("/", "");
			prefix = prefix.replace("\\", "");
			if (prefix.length > 8) {
				prefix = prefix.substring(0, 8);
			}
			userIdPrefix.setValue(prefix);
		}
	},

	onProducersWeekSow : function() {
		var me = this;
		var cmbProducersWeekSow = me.lookupReference('cmbProducersWeekSow').getValue();
		var dfStartOfProducersWeek = me.lookupReference('dfStartOfProducersWeek');
		if (cmbProducersWeekSow == 'ANY') {
			dfStartOfProducersWeek.setDisabledDays();
		} else if (cmbProducersWeekSow == 'SUNONLY') {
			dfStartOfProducersWeek.setDisabledDays([1, 2, 3, 4, 5, 6]);
		} else {
			dfStartOfProducersWeek.setDisabledDays([0, 2, 3, 4, 5, 6]);
		}
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientsForm');
		me.currentGrid = me.lookupReference('clientsGrid');
		var eorCombo = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		var txtFeinNumber = me.lookupReference('txtFeinNumber').getValue();
		txtFeinNumber = txtFeinNumber.replace("-", "");
		var formFieldValues = me.currentForm.getValues();
		var selectedGridRecord = me.currentGrid.getSelection();
		if(selectedGridRecord && selectedGridRecord.length > 0){
			var selectedClientRecord = selectedGridRecord[0].getData();
			if(formFieldValues.clientId != "" && formFieldValues.clientId != undefined && formFieldValues.clientId != null){
				formFieldValues.parentClientOrgId = selectedClientRecord.parentClientOrgId;
				formFieldValues.clientOrgId = selectedClientRecord.clientOrgId;
			}else{
				formFieldValues.parentClientOrgId = null;
				formFieldValues.clientOrgId = null;
			}
		}
		formFieldValues.feinNumber = txtFeinNumber;
		formFieldValues.eorId = eorCombo.getValue();
		formFieldValues.clientType = me.lookupReference('clientTypeCmb').getRawValue();
		formFieldValues.amDepartment = me.lookupReference('departmentCmb').getRawValue();
		formFieldValues.projectSpecialRule = me.lookupReference('projectSpecialRuleCmb').getRawValue();
		formFieldValues.projectCategory = me.lookupReference('projectCategoryCmb').getRawValue();
		formFieldValues.ccProdCo = me.lookupReference('ccProdCoCombo').getValue();
		var toggle = this.lookupReference('clientTimeFormatToggle');
		var activeVal = toggle ? toggle.getValue() : null;
		if (Ext.isArray(activeVal)) activeVal = activeVal[0];
		formFieldValues.isStandardTime = activeVal;
		delete formFieldValues.productionCompanyName;
		delete formFieldValues.producerNumber;
		delete formFieldValues.producerName;
		delete formFieldValues.majorClientNumber;
		delete formFieldValues.majorClientName;
		delete formFieldValues.orgType;
		delete formFieldValues.companyId;
		
		delete formFieldValues.trainingTrustLimitMet;
		delete formFieldValues.clientTrainingTrustLimitMetId;
		//For Client Training Trust Limit Met Dto List
		var clientTrainingTrustLimitMetDtoList = [];
		var trainingTrustLimitMetSelectorFieldList = me.lookupReference('trainingTrustLimitMetCmb').getValue();
		if (trainingTrustLimitMetSelectorFieldList.length != 0) {
			for (var i = 0; i < trainingTrustLimitMetSelectorFieldList.length; i++ ) {
				clientTrainingTrustLimitMetForm = me.lookupReference('clientTrainingTrustLimitMetForm').getValues();
				clientTrainingTrustLimitMetForm.clientId = me.lookupReference('txtClientId').getValue();
				clientTrainingTrustLimitMetForm.trainingTrustLimitMet = trainingTrustLimitMetSelectorFieldList[i];
				clientTrainingTrustLimitMetDtoList.push(clientTrainingTrustLimitMetForm);
			}
			formFieldValues.clientTrainingTrustLimitMetDtoList = clientTrainingTrustLimitMetDtoList;
		}
		
		if(me.lookupReference('isAutoSendInvoice').getValue()==1 && me.lookupReference('autoInvoiceReportGroupId').getValue()==null){
			Ext.Msg.alert('Warning','\'Auto Invoice Report Group\' is a required field');
			return;
		}
		if (formFieldValues.isUseNondiscretionaryPaycodes === undefined || formFieldValues.isUseNondiscretionaryPaycodes === null) {
			const selectedClient = me.currentGrid.getSelectionModel().getSelection();
			if(selectedClient && selectedClient.length > 0){
				formFieldValues.isUseNondiscretionaryPaycodes = selectedClient[0].data.isUseNondiscretionaryPaycodes;
			}
			else if(!Helper.isUserHasRole("Admin")){
				formFieldValues.isUseNondiscretionaryPaycodes=1;
			}
		}
		if (formFieldValues.hasPayPeriod === 1 ) {
			if((Ext.isEmpty(formFieldValues.payPeriodSOW) && Ext.isEmpty(formFieldValues.payPeriodStartDate))){
				Ext.Msg.alert('Warning', '\'Pay Period \' and \'Pay Period Start Date\' are required fields');
				return;
			}
			else if(Ext.isEmpty(formFieldValues.payPeriodSOW) || (Ext.isEmpty(formFieldValues.payPeriodStartDate) && formFieldValues.payPeriodSOW.toLowerCase() != 'Semi-monthly'.toLowerCase())){
				var msg = '';
				Ext.isEmpty(formFieldValues.payPeriodSOW) ? msg ='Pay Period ' : Ext.isEmpty(formFieldValues.payPeriodStartDate) ? msg = 'Pay Period Start Date' : '';
				Ext.Msg.alert('Warning', msg + ' is a required field');
				return;
			}
		}
		if (me.currentForm.isValid() && me.isValidContent()) {
			if (formFieldValues.clientId != null && formFieldValues.clientId != '') { // update the record
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true, false, true);

			} else { // new record saving
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false, true, false);
			}
			}
	},

	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('clientsForm');
		me.currentGrid = me.lookupReference('clientsGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		selectedRecord.createDate = null;
		delete selectedRecord.trainingTrustLimitMet;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},

	// common function to save/update the form
	saveFormDetails : function(currentGrid, currentForm, formFieldValues, isUpdate, isGridListRefresh, isNew) {
		formFieldValues.deleted = 0;
		if (!currentForm.isValid()) {
			return;
		}
		if (isUpdate) {
			// Showing the progress bar
			this.showProgressWindow('Updating, please wait...', 'Updating...');
		} else {
			// Showing the progress bar
			this.showProgressWindow('Saving, please wait...', 'Saving...');
		}
		// code to save record(create/update operation)
		this.submitFormDetails(Helper.CREATE_OPERATION, currentGrid, currentForm, formFieldValues, isGridListRefresh, isNew);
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
									var clientHeaderCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
									var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
									if (isNew) {
										if (clientHeaderCombo.getSelectedRecord() != undefined) {
											if (clientHeaderCombo.getValue() == record.clientId) {
												headerController.getTrackingKeyDetail(record.clientId, 0, record.trackingKeySetId);
											}
										}
									}
								} else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
									var headerClientCombo = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
									var headerController = Ext.ComponentQuery.query('app-header')[0].getController();
									headerClientCombo.setRawValue(record.clientName);
									localStorage.setItem('clientId', '0');
									localStorage.setItem('clientName', '');
									// clear the header store combo
									headerController.clearStoreData(false, true, true);
									// add code here on enter button
									headerController.closeClientTabs();
									Helper.setClientId(0);
									headerController.refreshClientList();
								}
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
						if(record.isUpdateFMSOrg){
							me.createOrUpdateClientFMSOrgDetails(record.clientId);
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
					//Ext.Msg.alert('Error', response.responseText);
					Helper.showMessage('Error', response.responseText, null, Ext.MessageBox.ERROR);
				} else {
					//Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},

	isValidContent : function() {
		var me = this;
		if (!me.lookupReference('rfActive').getValue()) {
			me.lookupReference('allowClientUseCheckBox').setValue(false);
		}
		var feinNumberLength = me.lookupReference('txtFeinNumber').getValue().replace(/-/g, '').length;
		if (feinNumberLength != 0 && feinNumberLength < 9) {
			Helper.showMessage('Error', 'FEIN number must be of 9 digits.', null, Ext.MessageBox.ERROR);
			me.lookupReference('txtFeinNumber').focus();
			return false;
		}
		if (me.lookupReference('allowClientUseCheckBox').getValue()) {
			if (me.lookupReference('clientCoordinatorField').getRawValue().length < 2) {
				Helper.showMessage('Error', 'For external use, you must enter a Client Email address', null, Ext.MessageBox.ERROR);
				me.lookupReference('clientCoordinatorField').focus();
				return false;
			}

			if (me.lookupReference('trackingKeySetCombo').getRawValue().length < 1) {
				Helper.showMessage('Error', 'For external use, you must select a default Tracking Key Set', null, Ext.MessageBox.ERROR);
				me.lookupReference('trackingKeySetCombo').focus();
				return false;
			}

			if (me.lookupReference('departmentCmb').getRawValue().length < 1) {
				Helper.showMessage('Error', 'For external use, you must select a default AM Department', null, Ext.MessageBox.ERROR);
				me.lookupReference('departmentCmb').focus();
				return false;
			}
		}
		if (me.lookupReference('startOfWorkPeriodField').getRawValue().length > 1) {
			Helper.showMessage('Warning', 'You set a value for the start of work period.  This should usually be left blank, and will have bad effects if it is set incorrectly.', null, Ext.MessageBox.WARNING);

		}

		if (me.lookupReference('txtUserIdPrefix').getRawValue().length < 1) {
			// Setting the useridprefix
			me.setUserIdPrefix();
		}

		return true;
	},

	onAutoSendInvoiceCheck : function() {
		var me = this;
		me.currentForm = me.lookupReference('clientsForm');
		me.currentGrid = me.lookupReference('clientsGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		if(me.lookupReference('isAutoSendInvoice').getValue()==0){
			me.lookupReference('autoInvoiceReportGroupId').disable();
		}else{
			me.lookupReference('autoInvoiceReportGroupId').enable();
			if(me.lookupReference('autoInvoiceReportGroupId').getValue()==null){
				me.lookupReference('autoInvoiceReportGroupId').setValue(selectedRecord.reportGroupId);
			}
		}
	},

	createOrUpdateClientFMSOrgDetails: function(clientId){
		var paramsObject = {
			clientId: clientId
		};
		Ext.Ajax.request({
			url: 'clientController/createOrUpdateClientFMSOrg',
			timeout: 90000, // 90 seconds
			method: 'POST',
			params: paramsObject,
			async: true,
			headers: {
				"Accept": "application/json"
			}
		});
	},

	clearProjectSpecialRuleCmb: function() {
		var me = this;
		me.lookupReference('projectSpecialRuleCmb').setValue(null);
		me.lookupReference('projectSpecialRuleCmb').getStore().removeAll();
		me.lookupReference('projectSpecialRuleCmb').disable();
	}
});
