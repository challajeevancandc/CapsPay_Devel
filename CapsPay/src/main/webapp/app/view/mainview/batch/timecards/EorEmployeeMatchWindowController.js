/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.EorEmployeeMatchWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.batch-employeematchwindow-viewctrl',
	mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
	
	parentViewController : null,
	
	onEorEmployeeRefreshBtnClick : function(btn) {
		var me = this;
		var isChecked = false;
		var lastName = null;
		var firstName = null;
		var ssn = null;
		
		if (me.lookupReference('cbFirstName').getValue()) {
			isChecked = me.isValidValue('tfFirstName',"First Name", btn);
			if (isChecked) {
				firstName = me.lookupReference('tfFirstName').getValue();
			}
		} 
		if (me.lookupReference('cbLastName').getValue()) {
			isChecked = me.isValidValue('tfLastName', "Last Name", btn);
			if (isChecked) {
				lastName = me.lookupReference('tfLastName').getValue();
			}
		}
		if (me.lookupReference('cbSsn').getValue()) {
			isChecked = me.isValidValue('tfSsn', "SSN", btn);
			if (isChecked) {
				ssn = me.lookupReference('tfSsn').getValue();
			}
		}
		if (!isChecked) {
			me.lookupReference('refreshBtn').enable();
			Helper.showMessage("Information", "At least one parameter must be selected and its value cannot be blank.", me.getView(), Ext.MessageBox.INFO);
			return;
		}
		
		var eorCmb = Ext.ComponentQuery.query('#headerEorComboItemId')[0];
		me.lookupReference('eorEmployeeDetail').reset();
		var eorEmployeeSearchStore = me.getStore('possibleEorEmployeeMatchList');
		eorEmployeeSearchStore.getProxy().setExtraParams({
			'firstName' : firstName,
			'lastName' : lastName,
			'ssn' : ssn,
			'eorId' : eorCmb.getValue()
		});
		eorEmployeeSearchStore.load(function(records,operation,success){
			if(success){
				if(eorEmployeeSearchStore.getCount() == 0){
					Helper.showMessage('EorEmployee Match Error','No matches found for this criteria.',me.getView(),Ext.MessageBox.ERROR);
				}
			}
		});
		
		me.lookupReference('refreshBtn').enable();
	},
	
	isValidValue : function(referenceName, fieldName, btn) {
		var me = this;
		var isChecked = false;
		if (me.lookupReference(referenceName).getValue().trim() != '') {
			isChecked = true;
			return isChecked;
		} else {
			Helper.showMessage("Information", fieldName+ " cannot be blank if selected", btn, Ext.MessageBox.INFO);
			return;
		}
	},
	
	onEorEmployeeMatchBtnClick : function(btn) {
		alert('onEorEmployeeMatchBtnClick');
	},
	
	onEmployeeWithNoEorEmployeeSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.getStore('possibleEorEmployeeMatchList').load();
		}
	},
	
	onPossibleEorEmployeeSelection : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.lookupReference('eorEmployeeDetail').loadRecord(selectedRecord);
		}
	}
				
});
