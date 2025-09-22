Ext.define('CapsPay.view.mainview.tax.mastertaxQuarterly.MastertaxController', {
	extend : 'Ext.app.ViewController',

	mixins : ['CapsPay.util.CommonToolbarFunction'],
	alias : 'controller.tax-mastertaxQuarterly-viewctrl',
	batchId : null,
	updatedBy : null,
	init: function() {
		console.log('✅ MastertaxController initialized');
	},

	onloadDataBtnClick : function () {
		var paramsObject = {
			startDate : '2023-01-01'
		};
		Ext.Ajax.setTimeout(600000);
		Ext.Ajax.request({
			url: 'masterTaxReportController/loadQuarterlyData',
			timeout: 600000,
			method: 'GET',
			params: paramsObject,
			success: function (response) {

			}
		});
	}
});
