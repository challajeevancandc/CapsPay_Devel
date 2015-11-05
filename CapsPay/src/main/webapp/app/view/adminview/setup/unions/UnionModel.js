/**
 * This class is the view model for the set up union detail view .
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.unions.UnionModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-union-viewmodel',
	requires : [ 'CapsPay.model.setup.Union', 'CapsPay.model.common.State',
	            'CapsPay.model.common.Country' ],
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
		},
		// For Country combo list
		countryList : {
			model : 'CapsPay.model.common.Country',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getCountryList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		// for State combo list
		stateList : {
			model : 'CapsPay.model.common.State',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'commonController/getStateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}

	}

});