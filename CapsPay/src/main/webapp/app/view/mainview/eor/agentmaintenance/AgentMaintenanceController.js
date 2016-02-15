/**
 * Main -> EOR - Agent Maintenance detail viewController
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.eor.agentmaintenance.AgentMaintenanceController', {
	extend : 'Ext.app.ViewController',
	/*
	 * this mixin provides the save/delete/update/clear/refresh
	 * functionality on respective button click
	 */
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	alias : 'controller.main-eor-agentmaintenance-viewctrl',
	requires:['CapsPay.view.common.note.NoteWindow'],
	
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			//Getting the current form object
			me.currentForm = me.lookupReference('agentMaintenanceForm');
			me.getStore('stateComboList').filter('iso' , selectedRecord.get('country'));
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			me.enableButtonsOnRecordSelection(me.currentForm);
		}
	},
	
	afterViewRender : function() {
		this.getStore('stateComboList').filter('iso' , 'US');
	},
	
	onCountrySelect : function(cmb, rec, eOpts) {
		var me = this;
		var countryCombo = me.lookupReference('countryCombo');
		me.lookupReference('stateCombo').clearValue();
		var stateStore = me.getStore('stateComboList');
		if (countryCombo.getValue()) {
			stateStore.filter('iso' , countryCombo.getValue());
		}
	},
	
	
	onNotesBtnClick : function(btn) {
		var me = this ;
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
	
	//overriding save functionality
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('agentMaintenanceForm');
		me.currentGrid = me.lookupReference('agentMaintenanceGrid');
		var formFieldValues = me.currentForm.getValues();
		//Mixin - function to save the form
		if(me.currentForm.isValid() && Validation.isValidZipCode(this.lookupReference('countryCombo'),me.lookupReference('stateCombo'),me.lookupReference('txtZip'))) {
		if (formFieldValues.agentId != null && formFieldValues.agentId != '') { // update the record
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, true);
		} else { // new record saving
			me.saveFormDetails(me.currentGrid, me.currentForm, formFieldValues, false);
		}
		}
	},
	
	// Reseting the form
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('agentMaintenanceForm'));
		me.getStore('stateComboList').filter('iso' , 'US');
	},
	
	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('agentMaintenanceGrid'), me.lookupReference('agentMaintenanceForm'));
		me.getStore('stateComboList').filter('iso' , 'US');
	},
	
	onDeleteBtnClick : function(btn) {
		this.currentForm =  this.lookupReference('agentMaintenanceForm');
		this.currentGrid = this.lookupReference('agentMaintenanceGrid');
		var selectedRecord  = this.currentGrid.getSelectionModel().getSelection()[0].data;
		selectedRecord.updateDatetime = null;
		selectedRecord.createDatetime = null ;
		this.deleteFormDetails(this.currentGrid, this.currentForm, selectedRecord);
	}
});
