/**
 * This class is the view model for the MonthlyWageCount view of inquiry section in main app.
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.monthlywagecount.MonthlyWageCountModel', {
    extend: 'Ext.app.ViewModel',
    alias: 'viewmodel.inquiry-monthlywagecount-viewmodel',
    requires:['CapsPay.model.inquiry.MonthlyWageCount'],
	stores:{
		monthlyWageCountList:{
			 model:'CapsPay.model.inquiry.MonthlyWageCount',
			 autoLoad: false,
			 proxy: {
		            type: 'ajax',
		            url:'monthlyWageCountController/getMonthlyWageCountList',
		            reader: {
		                type: 'json',
		                rootProperty: ''
		            }
		        }
		}
	}
   
});