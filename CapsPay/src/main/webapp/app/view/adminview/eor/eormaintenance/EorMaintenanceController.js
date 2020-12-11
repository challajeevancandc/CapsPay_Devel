/**
 * Eor - Eor maintenance detail ViewController.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.eor.eormaintenance.EorMaintenanceController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.eor-maintenance-viewctrl',
	// Overiding the mixin function to provide diferent functionality

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.currentForm = me.lookupReference('eorMaintenanceForm');
			me.getStore('stateComboList').filter('iso', selectedRecord.get('country'));
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);

			me.lookupReference('txtW2PeriodLastWorkDate').disable();
			me.lookupReference('txtW2PeriodLastWorkDate').reset();
			// Load effective dated rows combo store
			var eorStatusList = me.getStore('eorStatusList');
			eorStatusList.getProxy().setExtraParams({
				eorId : selectedRecord.get('eorId')
			});
			eorStatusList.load();
			var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
			if (saveBtn) {
				// enabling save button
				saveBtn.setDisabled(false);
			}
		}
	},

	afterViewRender : function() {
		var me = this;
		var stateStore = me.getStore('stateComboList');
		stateStore.filter('iso', 'US');
	},

	onCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var countryCombo = me.lookupReference('countryCombo');
		me.lookupReference('stateCombo').clearValue();
		var stateStore = me.getStore('stateComboList');
		if (countryCombo.getValue()) {
			stateStore.filter('iso', countryCombo.getValue());
		}
	},
	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('eorMaintenanceForm');
		me.currentGrid = me.lookupReference('eorMaintenanceGrid');
		var formFieldValues = me.currentForm.getValues();
		var eorStatusGrid = me.lookupReference('eorStatusGrid').getSelection()[0];
		if (eorStatusGrid != undefined && (eorStatusGrid.get('status') == 'Open' || eorStatusGrid.get('status') == 'PreClose' || eorStatusGrid.get('status') == 'Pre-Close') && Permission.getIsMasterAdmin()) {
			formFieldValues.eorStatusId = eorStatusGrid.get('eorStatusId');
			formFieldValues.eorYear = eorStatusGrid.get('eorYear');
		}
		if (me.currentForm.isValid() && Validation.isValidZipCode(me.lookupReference('countryCombo'), me.lookupReference('stateCombo'), me.lookupReference('txtZip'))) {
			// update the record
			if (formFieldValues.eorId != null && formFieldValues.eorId != '') {
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
			} /*
				 * else { // new record saving me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false); }
				 */
		}
	},

	onClearBtnClick : function(btn) {
		var me = this;
		me.getStore('eorStatusList').removeAll();
		me.lookupReference('txtW2PeriodLastWorkDate').disable();
		me.lookupReference('txtW2PeriodLastWorkDate').setMaxValue();
		me.lookupReference('txtW2PeriodLastWorkDate').setMinValue();
		me.resetFormFields(me.lookupReference('eorMaintenanceForm'));
		me.getStore('stateComboList').filter('iso', 'US');
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(true);
		}
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.getStore('eorStatusList').removeAll();
		me.lookupReference('txtW2PeriodLastWorkDate').disable();
		me.lookupReference('txtW2PeriodLastWorkDate').setMaxValue();
		me.lookupReference('txtW2PeriodLastWorkDate').setMinValue();
		me.reloadGrid(me.lookupReference('eorMaintenanceGrid'), me.lookupReference('eorMaintenanceForm'));
		me.getStore('stateComboList').filter('iso', 'US');
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', me.getView())[0];
		if (saveBtn) {
			// enabling save button
			saveBtn.setDisabled(true);
		}
	},

	initViewModel : function(viewModel) {
		this.lookupReference('txtW2PeriodLastWorkDate').disable();
		var saveBtn = Ext.ComponentQuery.query('button[text="Save"]', this.getView())[0];
		if (saveBtn != undefined)
			saveBtn.setDisabled(true);
	},
	
	onEORStatusSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		me.lookupReference('txtW2PeriodLastWorkDate').setMaxValue();
		me.lookupReference('txtW2PeriodLastWorkDate').setMinValue();
		if (selectedRecord != undefined && (selectedRecord.get('status') == 'Open' || selectedRecord.get('status') == 'PreClose' || selectedRecord.get('status') == 'Pre-Close')) {
			me.lookupReference('txtW2PeriodLastWorkDate').setMaxValue(selectedRecord.get('eorYear')+'-12-31');
			me.lookupReference('txtW2PeriodLastWorkDate').setMinValue(selectedRecord.get('eorYear')+'-01-01');
			if (Permission.getIsMasterAdmin()) {
				me.lookupReference('txtW2PeriodLastWorkDate').enable();
			}
			me.lookupReference('txtW2PeriodLastWorkDate').setValue(selectedRecord.get('w2PeriodLastWorkDate'));
		} else {
			me.lookupReference('txtW2PeriodLastWorkDate').reset();
			me.lookupReference('txtW2PeriodLastWorkDate').disable();
		}
	},
	
	submitFormDetails : function(operation, currentGrid, currentForm, formValues, isGridListRefresh) {
		// add login user id
		formValues.updateUser = Helper.getLoginUserId();
		var me = this;
		// Validating form data
		if (!currentForm.isValid()) {
			return;
		}
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			jsonData : formValues,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						if (me.showPageSpecificMessageBasedUponUpdateCount(record)) {
							if (currentGrid.modelName != undefined) {
								if (isGridListRefresh == null || !isGridListRefresh) {
									var modelObj = Ext.create(currentGrid.modelName);
									Ext.apply(modelObj.data, record);
									var uniqueFieldNameToSearch = modelObj.getIdProperty();
									var uniqueValueToSearch = modelObj.get(uniqueFieldNameToSearch);
									if (record.updateCount != undefined && record.updateCount >= 0) {
										me.updateStoreRecord(operation, record, currentGrid, currentForm, uniqueFieldNameToSearch, uniqueValueToSearch);
									}
								} else {
									// reload grid data if isGridListRefresh = true
									me.reloadGrid(currentGrid, currentForm);
								}
								me.getStore('eorStatusList').removeAll();
								me.lookupReference('txtW2PeriodLastWorkDate').disable();
								me.lookupReference('txtW2PeriodLastWorkDate').setMaxValue();
								me.lookupReference('txtW2PeriodLastWorkDate').setMinValue();
							} else {
								// Hide the progress bar upon success of operation
								Ext.MessageBox.hide();
							}
						}
					}
				} catch (ex) {
					Ext.MessageBox.hide();
					if (ex.Message) {
						Ext.Msg.alert('Status', 'Exception: ' + ex.Message);
					}
				}
			},
			failure : function(response) {
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				}
			}
		});
	}
});