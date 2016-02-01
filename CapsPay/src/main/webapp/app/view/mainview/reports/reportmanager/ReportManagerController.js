/**
* view controller of ReportManager view
* @author svangara
*/

Ext.define('CapsPay.view.mainview.reports.reportmanager.ReportManagerController', {
    extend: 'Ext.app.ViewController',
    /*this mixin provides the save/delete/update/clear/refresh functionality on respective button click*/
    mixins : [ 'CapsPay.util.CommonToolbarFunction' ],
    alias: 'controller.reports-reportmanager-viewctrl',
    
    onRefreshBtnClick : function(btn) {
			var me = this;
/*			me.lookupReference('gridReportIntervalCmb').clearValue();
			me.lookupReference('gridSearchOptionCmb').clearValue();*/
/*			me.lookupReference('gridReportTypesCmb').clearValue();
			me.lookupReference('gridProgramTypesCmb').clearValue();*/
			me.fetchReportManagerList();
		
			/*me.lookupReference('preInvoiceAuditForm').reset();*/
		},
		fetchReportManagerList : function() {
			var me = this;
			var userId = Helper.getLoginUserId();

			var reportInterval = me.lookupReference('gridReportIntervalCmb').getRawValue();
			var searchOptional = me.lookupReference('gridSearchOptionCmb').getRawValue();
			var searchText = me.lookupReference('searchrfeild').getValue();
			var reportType = me.lookupReference('gridReportTypesCmb').getRawValue();
			var programTypes = me.lookupReference('gridProgramTypesCmb').getRawValue();
			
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
