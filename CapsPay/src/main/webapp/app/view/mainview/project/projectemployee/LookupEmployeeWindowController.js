/**
 * Admin's setup - cost code search view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.LookupEmployeeWindowController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.project-projectemployee-lookupemployeesearch-viewctrl',
	parentViewController : null,

	onGridRecordSelect : function(view, selectedRecord, item, index, event) {
		var me = this;
		if (selectedRecord != undefined) {
			me.parentViewController.lookupReference('txtLastName').setValue(selectedRecord.get('lastName'));
			me.parentViewController.lookupReference('txtFirstName').setValue(selectedRecord.get('firstName'));
			me.parentViewController.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
			me.parentViewController.lookupReference('txtEmployeeId').setValue(selectedRecord.get('clientEmployeeId'));
			me.parentViewController.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
			me.parentViewController.lookupReference('txtEorEmployeeTypeId').setValue(selectedRecord.get('employeeTypeId'));
			me.parentViewController.checkProjectEmployeeExistOrNot(selectedRecord, me);
			// close the window
			// me.getView().destroy();
		}
	},

	onEnterClick : function(button, e, options) {
		if (e.getKey() == e.ENTER) {
			this.onSearchLookupBtnClick(button, e, options);
		}
	},

	onSearchLookupBtnClick : function(btn) {
		var me = this;
		var txtLastName = me.lookupReference('txtLastName').getValue();
		var txtFirstName = me.lookupReference('txtFirstName').getValue();
		var txtSSN = me.lookupReference('txtSSN').getValue();
		if (txtSSN != null && txtSSN != '') {
			txtSSN = txtSSN.replace(/-/g, "");
		}
		var clientCmb = Ext.ComponentQuery.query('#headerClientComboItemId')[0];
		var projectCmb = Ext.ComponentQuery.query('#headerProjectComboItemId')[0];
		var lookupEmployeeSearchStore = me.getStore('lookupEmployeeSearchList');

		if (projectCmb.getValue()) {
			lookupEmployeeSearchStore.getProxy().setExtraParams({
				'clientId' : clientCmb.getValue(),
				'projectId' : projectCmb.getValue(),
				'lastName' : txtLastName,
				'firstName' : txtFirstName,
				'ssn' : txtSSN
			});
			lookupEmployeeSearchStore.load(function(records, operation, success) {
				if (success) {
					if (lookupEmployeeSearchStore.getCount() == 1) {
						var selectedRecord = lookupEmployeeSearchStore.getAt(0);
						me.parentViewController.lookupReference('txtLastName').setValue(selectedRecord.get('lastName'));
						me.parentViewController.lookupReference('txtFirstName').setValue(selectedRecord.get('firstName'));
						me.parentViewController.lookupReference('txtSSN').setValue(selectedRecord.get('ssn'));
						me.parentViewController.lookupReference('txtEmployeeId').setValue(selectedRecord.get('clientEmployeeId'));
						me.parentViewController.lookupReference('txtEorEmployeeId').setValue(selectedRecord.get('eorEmployeeId'));
						me.parentViewController.lookupReference('txtEorEmployeeTypeId').setValue(selectedRecord.get('employeeTypeId'));
						me.parentViewController.checkProjectEmployeeExistOrNot(selectedRecord, me);
						// me.getView().destroy();
					}
				}
			});
		}
	}
});
