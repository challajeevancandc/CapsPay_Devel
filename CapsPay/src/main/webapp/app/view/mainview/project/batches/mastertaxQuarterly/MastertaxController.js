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
		var quarterlyTaxParamsDto;
		quarterlyTaxParamsDto['startDate'] = '2023-01-01';

	}
});
