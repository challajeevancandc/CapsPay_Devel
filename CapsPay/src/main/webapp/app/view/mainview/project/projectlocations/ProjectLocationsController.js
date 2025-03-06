/**
 * view controller of ProjectLocations view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectlocations.ProjectLocationsController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.project-projectlocations-viewctrl',

	onLocationCodeSelect : function(cmb, record, eOpts) {
		var me = this;
		if (record.get('locationName') == 'Georgia' || record.get('locationName').toUpperCase() == 'Louisiana'.toUpperCase() || record.get('locationName').toUpperCase() == 'Massachusetts'.toUpperCase()  || record.get('locationName').toUpperCase().startsWith('New Jersey'.toUpperCase())) {
			Helper.showMessage('Warning', "You have selected a state with additional requirements if you are filing for a film tax incentive. Please contact your Payroll Coordinator or our Tax Incentive for additional information.", null, Ext.MessageBox.ALERT);
		}
		me.lookupReference('cmbCountry').setValue(record.get('country'));
		if (record.get('country') != 'US' || record.get('country') != 'CA') {
			me.onCountrySelect();
		} else {
			me.onCountrySelect();
		}
		me.lookupReference('txtLocationName').setValue(record.get('locationName'));
		me.lookupReference('txtCity').setValue(record.get('city'));
		me.lookupReference('cmbState').setValue(record.get('state'));
		me.lookupReference('txtZip').setValue(record.get('zip'));
		me.lookupReference('cmbCountry').setValue(record.get('country'));
		me.lookupReference('geoCodeField').setValue(record.get('geocode'));
	},

	onProjectLocationViewRender : function() {
		var me = this;
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var store = me.getStore('projectLocationsList');
		var projectLocationStore = me.getStore('locationComboList');
		var updateUser = Helper.getLoginUserId();
		if (clientCmb.getValue()) {
			projectLocationStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'isExternalUser' : Helper.isClientUser() ? 1 : 0
			});
			projectLocationStore.load();
		}
		// load project combo based on client selection header combo
		if (projectCmb.getValue()) {
			// To populate Union Local Combo based on contractID
			store.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'isExternalUser' : Helper.isClientUser() ? 1 : 0,
				'isCopyLocations' : false,
				'updateUser' : updateUser
			});
			store.load();
		}

		var countryCombo = me.lookupReference('cmbCountry');
		var stateStore = me.getStore('stateComboList');
		stateStore.filter('iso', countryCombo.getValue());
	},

	onAddAllLocationsBtnClick : function() {
		var me = this;
		// copyPreviousYear
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var store = me.getStore('projectLocationsList');
		var updateUser = Helper.getLoginUserId();
		Ext.Msg.show({
			title : 'Confirm',
			msg : 'Are you sure you want to add all the contract work locations to this project?',
			buttons : Ext.Msg.YESNO,
			icon : Ext.Msg.QUESTION,
			fn : function(btn) {
				if (btn === 'yes') {
					// Showing the progress bar
					store.getProxy().setExtraParams({
						'projectId' : projectCmb.getValue(),
						'isExternalUser' : Helper.isClientUser() ? 1 : 0,
						'isCopyLocations' : true,
						'updateUser' : updateUser
					});
					store.load();
				} else {
					return;
				}
			}
		});

	},
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.currentForm = me.lookupReference('projectLocationsForm');
			me.getStore('stateComboList').filter('iso', selectedRecord.get('country'));
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			if (!Ext.isEmpty(selectedRecord.get('batchUse'))) {
				me.lookupReference('locationCmb').setReadOnly(true);
				me.lookupReference('cmbState').setReadOnly(true);
				me.lookupReference('txtZip').setReadOnly(true);
				me.lookupReference('batchUseRef').setValue(selectedRecord.get('batchUse'));
			} else {
				me.lookupReference('locationCmb').setReadOnly(false);
				me.lookupReference('cmbState').setReadOnly(false);
				me.lookupReference('txtZip').setReadOnly(false);
			}
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},

	onCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var countryCombo = me.lookupReference('cmbCountry');
		me.lookupReference('cmbState').clearValue();
		var stateStore = me.getStore('stateComboList');
		if (countryCombo.getValue()) {
			stateStore.filter('iso', countryCombo.getValue());
		}
	},

	onRefreshBtnClick : function(btn) {
		var me = this;
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var updateUser = Helper.getLoginUserId();
		if (projectCmb.getValue()) {
			me.lookupReference('projectLocationsGrid').getStore().clearFilter();
			var gridStore = me.lookupReference('projectLocationsGrid').getStore();
			gridStore.getProxy().setExtraParams({
				'projectId' : projectCmb.getValue(),
				'isExternalUser' : Helper.isClientUser() ? 1 : 0,
				'isCopyLocations' : false,
				'updateUser' : updateUser
			});
			gridStore.load();
		}
		me.clearFormsField();
		me.refreshCombosInView();
	},

	onClearBtnClick : function(btn) {
		var me = this;
		me.clearFormsField();
	},

	clearFormsField : function() {
		var me = this;
		me.resetFormFields(me.lookupReference('projectLocationsForm'));
		me.lookupReference('locationCmb').setReadOnly(false);
		me.lookupReference('cmbState').setReadOnly(false);
		me.lookupReference('txtZip').setReadOnly(false);
		me.getStore('stateComboList').filter('iso', 'US');
	},

	// Saving/Updating the form
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('projectLocationsForm');
		me.currentGrid = me.lookupReference('projectLocationsGrid');
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var formFieldValues = me.currentForm.getValues();
		formFieldValues.projectId = projectCmb.getValue();

		if (me.lookupReference('locationCmb').getSelectedRecord()) {
			formFieldValues.locationCode = me.lookupReference('locationCmb').getSelectedRecord().get('locationCode');
		}
		if (me.currentForm.isValid() && me.isValidContent()) {
			if (me.lookupReference('cmbCountry').getRawValue() == 'USA' && formFieldValues.zip.length != 5) {
				Helper.showMessage('Zip Error', "Zip code should be 5 digits.", null, Ext.MessageBox.INFO);
			} else {
				if (formFieldValues.projectLocationId != null && formFieldValues.projectLocationId != '' && formFieldValues.projectLocationId != 0) { // update the record
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
				} else { // new record saving
					if(Helper.isClientUser()){
						formFieldValues.source = 'CapsPay-Ext';
					}else{
						formFieldValues.source = 'CapsPay-Int';
					}
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
				}
			}
		}
	},

	onDeleteBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('projectLocationsForm');
		me.currentGrid = me.lookupReference('projectLocationsGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		var batchUse = selectedRecord.batchUse;
		var locationCode = selectedRecord.locationCode;
		if (batchUse.length == 0) {
			me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
		} else {
			Ext.Msg.show({
				title : 'Confirm',
				msg : 'Are you sure you want to delete this row?',
				buttons : Ext.Msg.YESNO,
				icon : Ext.Msg.QUESTION,
				fn : function(btn) {
					if (btn === 'yes') {
						Helper.showMessage('Error', 'Location ' + locationCode + ' is in use in batch ' + batchUse + '. No rows have been deleted.', null, Ext.MessageBox.INFO);
					} else {
						return;
					}
				}

			});
		}

	},

	isValidContent : function() {
		var me = this;
		if ((me.lookupReference('locationCmb').getSelectedRecord().get('state')) != (me.lookupReference('cmbState').getRawValue())) {
			Helper.showMessage('Address Error', 'The address State must match the state for the location.', null, Ext.MessageBox.INFO);
			return false;
		}
		return true;
	}
});
