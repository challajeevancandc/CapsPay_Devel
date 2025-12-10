/**
 * Main -> EOR - Agent Maintenance detail viewController
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenanceController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh functionality on respective button click
	 */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.main-eor-agentmaintenance-viewctrl',
	requires : ['CapsPay.view.common.note.NoteWindow'],
	previousActiveValue : null,
	isExistingAgent : null,
	isActiveCheckBoxDisabled : false,

	// on grid record select event
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.currentForm = me.lookupReference('agentMaintenanceForm');
			me.getStore('stateComboList').filter('iso', selectedRecord.get('country'));
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
			me.previousActiveValue = selectedRecord.get('isActive');
			var selectedAgent = selectedRecord.get('agentId') != null && selectedRecord.get('agentId') !== '';
			if (selectedAgent && !Permission.getIsMasterAdmin() && !Permission.isUserAuthorized('InactivateAgent', null)) {
				me.lookupReference('isActiveCheckBox').disable();
				me.isActiveCheckBoxDisabled = true;
			}
		}
	},

	afterViewRender : function() {
		this.getStore('stateComboList').filter('iso', 'US');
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

	onNotesBtnClick : function(btn) {
		var me = this;
		var agentNoteWindow = Ext.create('CapsPay.view.common.note.NoteWindow');
		var agentNoteController = agentNoteWindow.getController();
		agentNoteController.lookupReference('txtParentKey').setValue(me.lookupReference('txtAgentId').getValue());
		agentNoteController.lookupReference('txtParentTable').setValue('AGENT');

		agentNoteController.lookupReference('isShowOnInvoiceColumn').hide();
		agentNoteController.lookupReference('isShowOnInvoiceCb').hide();

		var parentKey = me.lookupReference('txtAgentId').getValue();
		var parentTable = 'AGENT';
		var noteStore = agentNoteController.getStore('noteWindowList');
		noteStore.getProxy().setExtraParams({
			'parentKey' : parentKey,
			'parentTable' : parentTable
		});
		noteStore.load();
		// pass parent controller to pop up window
		agentNoteController.parentViewController = me;
	},

	// overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('agentMaintenanceForm');
		me.currentGrid = me.lookupReference('agentMaintenanceGrid');
		var formFieldValues = me.currentForm.getValues();
		// Mixin - function to save the form
		if (me.currentForm.isValid() &&
			Validation.isValidZipCode(
				me.lookupReference('countryCombo'),
				me.lookupReference('stateCombo'),
				me.lookupReference('txtZip')
			)) {
			var isExistingAgent = formFieldValues.agentId != null && formFieldValues.agentId !== '';
			if (isExistingAgent) {
				if (me.previousActiveValue == 1 && formFieldValues.isActive == 0) {
					me.checkEmployeeByAgentId(formFieldValues.agentId, function (count) {
						if (count === null) {
							return; // server error already handled
						}
						if (count > 0) {
							Helper.showMessage(
								'Error',
								'Agent cannot be inactivated because they are currently linked to one or more employees.',
								null,
								Ext.MessageBox.ERROR
							);
						} else if (count === 0) {
							me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
						}
					});
				} else {
					formFieldValues.isActive = me.isActiveCheckBoxDisabled ? me.previousActiveValue : formFieldValues.isActive;
					me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
				}
			} else { // new record saving
				formFieldValues.isActive = 1;
				me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
			}
		}
	},

	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.lookupReference('isActiveCheckBox').enable();
		me.resetFormFields(me.lookupReference('agentMaintenanceForm'));
		me.getStore('stateComboList').filter('iso', 'US');
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.lookupReference('isActiveCheckBox').enable();
		me.reloadGrid(me.lookupReference('agentMaintenanceGrid'), me.lookupReference('agentMaintenanceForm'));
		me.getStore('stateComboList').filter('iso', 'US');
	},

	onDeleteBtnClick : function(btn) {
		var me = this;
		me.lookupReference('isActiveCheckBox').enable();
		me.currentForm = me.lookupReference('agentMaintenanceForm');
		me.currentGrid = me.lookupReference('agentMaintenanceGrid');
		var selectedRecord = me.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		selectedRecord.createDatetime = null;
		me.deleteFormDetails(me.currentGrid, me.currentForm, selectedRecord);
	},

	checkEmployeeByAgentId : function(agentId, callback) {
		Ext.Ajax.request({
			url : 'agentMaintenanceController/checkEmployeeByAgentId',
			timeout: 36000,
			method : 'POST',
			params : {
				'agentId' : agentId
			},
			success : function(response, opts) {
				var data = Ext.decode(response.responseText);
				if (callback) {
					callback(data);
				}
			},
			failure : function(response, opts) {
				Ext.Msg.alert('Error', 'Server error occurred. Please contact capspay support.');
				if (callback) {
					callback(null);
				}
			}
		});
	}
});
