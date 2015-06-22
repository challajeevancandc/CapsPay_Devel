/**
 * This class is the view model for the set up union detail view .
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.unions.UnionDetailModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setupunionviewmodel',
	requires : [ 'CapsPay.model.setup.Union' ],
	stores : {
		setupUnions : {
			model : 'CapsPay.model.setup.Union',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'unionController/getUnionsList',//CapsPay.util.Helper.getServicePath()+'Employees.json',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});