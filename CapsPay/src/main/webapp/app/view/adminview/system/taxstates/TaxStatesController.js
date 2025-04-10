Ext.define('CapsPay.view.adminview.system.taxstates.TaxStatesController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.system-taxstates-viewctrl',
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.lookupReference('tbSaveBtn').enable();
			me.currentForm = me.lookupReference('taxStatesForm');
			me.currentForm.loadRecord(selectedRecord);
			
		}
	},
	afterViewRender : function() {
		var me = this;		
	},
	onSaveBtnClick : function(btn) {
		var me = this;
		me.currentForm = me.lookupReference('taxStatesForm');
		me.currentGrid = me.lookupReference('taxStatesGrid');
		var formFieldValues = me.currentForm.getValues();
			// update the record
		var taxStateDto = [];
		var selectedRecord = me.lookupReference('taxStatesGrid').getSelectionModel().getSelection();
		var count = selectedRecord.length;
		for (var i = 0; i < count; i++ ) {
			var formFieldValues = me.lookupReference('taxStatesForm').getValues();
			formFieldValues.updateUser = Helper.getLoginUserId();
			formFieldValues.isAffectsMpRule= me.lookupReference('isAffectsMpRule').getValue() ? 1 : 0;
			formFieldValues.isAffectsOtRule=me.lookupReference('isAffectsOtRule').getValue() ? 1 : 0;
			taxStateDto.push(formFieldValues);
		}
			if (formFieldValues.taxStateId != 0) {
				me.submitFormDetails(me.currentForm, taxStateDto);
			} else { // new record saving
				me.submitFormDetails(me.currentForm, taxStateDto);
			}
	},
	submitFormDetails : function(currentForm,taxStateDto) {
		var me = this;
		me.showProgressWindow('Saving, please wait...', 'Saving...');
		Ext.Ajax.setTimeout(6000000);
		Ext.Ajax.request({
			url : currentForm.url,
			timeout : 6000000, // 120 seconds
			method : 'POST',
			headers : {
				"Accept" : "application/json"
			},
			jsonData : taxStateDto,
			success : function(response) {
				try {
					var record = Ext.decode(response.responseText);
					if (record != undefined) {
						Ext.MessageBox.hide();
						me.reloadGrid(me.lookupReference('taxStatesGrid'), me.lookupReference('taxStatesForm'));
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
				Ext.MessageBox.hide();
				if (response.responseText) {
					Ext.Msg.alert('Error', response.responseText);
				} else {
					// Ext.Msg.alert('Whoops', 'Something wrong happened!');
				}
			}
		});
	},
	
	onClearBtnClick : function(btn) {
		var me = this;
		me.resetFormFields(me.lookupReference('taxStatesForm'));
		me.lookupReference('tbSaveBtn').disable();
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('taxStatesGrid'), me.lookupReference('taxStatesForm'));
	},
	onNonDiscretionaryClick :function(){
		var me = this;
		var formFieldValues = me.currentForm.getValues();
			if (formFieldValues.isNondiscretionary == 0) {
					me.lookupReference('isAffectsMpRule').setValue(0);
					// me.lookupReference('isAffectsOtRule').setValue(0);
			}else if(formFieldValues.isNondiscretionary == 1){
					  me.lookupReference('isAffectsMpRule').setValue(1);
					  // me.lookupReference('isAffectsOtRule').setValue(1);
			}
	},
	onAffectsOtRuleClick : function(){
		var me = this;
		var formFieldValues = me.currentForm.getValues();
		if (formFieldValues.isAffectsMpRule == 0 && formFieldValues.isAffectsOtRule==0) {
				me.lookupReference('isNondiscretionary').setValue(0);
			}
	},
	onAffectsMPRuleClick : function(){
		var me = this;
		var formFieldValues = me.currentForm.getValues();
		if (formFieldValues.isAffectsMpRule == 0 && formFieldValues.isAffectsOtRule==0) {
				me.lookupReference('isNondiscretionary').setValue(0);
			}
	},
	
});
