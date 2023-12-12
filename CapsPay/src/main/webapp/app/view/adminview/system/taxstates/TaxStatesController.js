Ext.define('CapsPay.view.adminview.system.taxstates.TaxStatesController', {
	extend : 'Ext.app.ViewController',
	/* this mixin provides the save/delete/update/clear/refresh functionality on respective button click */
	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.system-taxstates-viewctrl',
	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		if (selectedRecord != undefined) {
			var me = this;
			// Getting the current form object
			me.currentForm = me.lookupReference('taxStatesForm');
			// load record in form
			me.currentForm.loadRecord(selectedRecord);
			// calling this mixin function to enable the toolbar
			// buttons like save/delete/duplicate
			//me.enableButtonsOnRecordSelection(me.currentForm);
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
	},

	// Refreshing the grid data
	onRefreshBtnClick : function(btn) {
		var me = this;
		me.reloadGrid(me.lookupReference('taxStatesGrid'), me.lookupReference('taxStatesForm'));
	},
	
});
