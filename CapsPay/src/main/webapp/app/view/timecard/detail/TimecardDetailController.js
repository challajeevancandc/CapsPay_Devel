/**
 * Timecard Expense view controller
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.detail.TimecardDetailController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-detail-viewctrl',
	requires : ['CapsPay.model.timecard.Detail'],
	timecardHeaderId : null,
	
	onDetailsCloseBtnClick : function(btn) {
		var me = this;
		me.getView().destroy();
	},
	
	onDetailsRefreshBtnClick : function(btn) {
		var me = this;
		me.getDetails(me.timecardHeaderId);
	},
	
	getDetails : function(timecardHeaderId) {
		var me = this;
		if(timecardHeaderId != null) {
			var detailsGrid = Ext.ComponentQuery.query('#detailsGrid', me.getView())[0];
			var detailsStore = detailsGrid.getStore();
			detailsStore.removeAll();
			var extraParams = {
					'timecardHeaderId' : timecardHeaderId,
					'isClientUser' : Helper.isClientUser() == 1 ? 1 : 0
			};
			var storeObject = Helper.getStoreObject("crewTimecardController/getTimecardDetails", 'CapsPay.model.timecard.Detail', extraParams, false);
			storeObject.load(function(records, operation, success) {
				if(success) {
					if(operation._response.responseText != "") {
						var timecardDetailsData = Ext.decode(operation._response.responseText);
						//load timecard details
						detailsStore.loadData(timecardDetailsData);
					}
				}
			});
		}
		
	}
});