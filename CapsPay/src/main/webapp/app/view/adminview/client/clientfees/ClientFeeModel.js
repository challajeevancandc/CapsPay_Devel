/**
 * Client - Client Fee detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientfees.ClientFeeModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.client-clientfee-viewmodel',
	requires : ['CapsPay.model.client.ClientFee', 'CapsPay.model.setup.FeeType'],
	stores : {
		clientFeeList : {
			model : 'CapsPay.model.client.ClientFee',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'clientFeesController/getClientFeesList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		clientEfectiveDateComboList : {
			fields : [{
				name : 'id',
				type : 'int'
			}, {
				name : 'effectiveDate',
				type : 'string'
			}],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'clientFeesController/getClientFeeEffectiveDateList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		feeTypeComboList : {
			model : 'CapsPay.model.setup.FeeType',
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url : 'feeTypeController/getFeeTypeComboList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	}

});