/**
 * Timecard W4Info view controller
 * 
 * @author Shaun
 */

Ext.define('CapsPay.view.timecard.w4info.W4InfoController', {
	extend : 'Ext.app.ViewController',
	alias : 'controller.timecard-w4info-viewctrl',
	requires : ['CapsPay.model.timecard.W4Info'],
	eorEmployeeId : null,
	currentEmployee: null,

	onW4InfoCloseBtnClick : function(btn) {
		var me = this;
		me.getView().destroy();
	},

	getW4InfoDetails : function(eorEmployeeId, currentEmployee) {
		var me = this;
		var w4InfoDetails = me.lookupReference('w4InfoForm');
		if(eorEmployeeId != null){
			var extraParams = {
			'eorEmployeeId' : eorEmployeeId
		};
		var storeObject = Helper.getStoreObject("eorEmployeeController/getW4InfoDataDetails", 'CapsPay.model.timecard.W4Info', extraParams, false);
			storeObject.load(function(records, operation, success) {
				if (success && operation._response.responseText != "") {					
					var w4InfoDetailsData = Ext.decode(operation._response.responseText);
					//Ext.apply(w4Record.data, w4InfoDetailsData);
					//w4InfoWindow.down('#w4InfoItemId').loadRecord(w4Record);					
					var w4InfoRecord = Ext.create('CapsPay.model.timecard.W4Info', w4InfoDetailsData);
					w4InfoDetails.loadRecord(w4InfoRecord);	
					me.lookupReference('nameItem').setValue(currentEmployee);	
					if(w4InfoDetailsData.isCurrentW4Federal == 0){
						me.lookupReference('additionalWh').setValue(w4InfoDetailsData.currentW4FederalExtraWithholding);
						me.lookupReference('extraWh').setValue(null);
						me.lookupReference('dependentAmt').setValue(null);
						me.lookupReference('otherIncome').setValue(null);
						me.lookupReference('deductions').setValue(null);
					}else if(w4InfoDetailsData.isCurrentW4Federal == 1){
						me.lookupReference('numAllowances').setValue(null);
						me.lookupReference('additionalWh').setValue(null);
						me.lookupReference('extraWh').setValue(w4InfoDetailsData.currentW4FederalExtraWithholding);
					}			
				}
		 });
		}		
	}
});