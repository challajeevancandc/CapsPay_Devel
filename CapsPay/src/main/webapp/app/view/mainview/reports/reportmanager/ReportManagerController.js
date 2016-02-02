/**
* view controller of ReportManager view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.reports.reportmanager.ReportManagerController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.reports-reportmanager-viewctrl',
	populateDefaultValuesRender : function() {
		// Write code here to populate default values in view
		// after view render
		var me = this;
		var reportIntervalStore = me.getStore('reportIntervalComboList');
		reportIntervalStore.load(function(records, operation, success) {
					if (success && records.length > 0) {
						me.lookupReference('gridReportIntervalCmb').setValue(5);
					}
				});
		// get list
		me.fetchReportManagerList();
	},
        onRefreshBtnClick : function(btn) {
			var me = this;
			me.fetchReportManagerList();
		},
		
		onFieldValueEnter : function(field, e) {
			var me = this;
			 if (e.getKey() == e.ENTER) {
				 me.fetchReportManagerList();
			 }

		},
		
		fetchReportManagerList : function() {
			var me = this;
			var userId = Helper.getLoginUserId();

			var reportInterval = me.lookupReference('gridReportIntervalCmb').getValue();
			var searchOptional = me.lookupReference('gridSearchOptionCmb').getRawValue();
			var searchText = me.lookupReference('searchrfeild').getValue();
			var reportType = me.lookupReference('gridReportTypesCmb').getRawValue();
			var programTypes = me.lookupReference('gridProgramTypesCmb').getValue();
			
			var reportManagerListStore = me.getStore('reportManagerList');
			if (userId > 0) {
			
				reportManagerListStore.getProxy().setExtraParams({
									'userId' : userId,
									'reportInterval' : reportInterval ? reportInterval : null,
									'searchOptional' : searchOptional ? searchOptional : null,
									'searchText' : searchText ? searchText : null,
									'reportType' : reportType ? reportType : null,
									'programType' : programTypes ? programTypes : null
								});
				reportManagerListStore.load();
			} else {
				reportManagerListStore.removeAll();
			}
		}
});
