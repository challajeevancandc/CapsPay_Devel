/**
 * This class is the view model for the set up union detail view .
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.unions.UnionModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-union-viewmodel',
	requires : [ 'CapsPay.model.setup.Union' ],
	stores : {
		setupUnionList : {
			model : 'CapsPay.model.setup.Union',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'unionController/getUnionList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});