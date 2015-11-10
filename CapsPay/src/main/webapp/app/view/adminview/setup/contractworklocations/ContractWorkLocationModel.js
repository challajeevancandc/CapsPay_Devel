/**
 * This class is the view model for the set up contract work locations detail
 * view of the application.
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocationModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.ContractWorkLocation',
			'CapsPay.model.ComboModel' ],
	alias : 'viewmodel.setup-contractworklocations-viewmodel',
	stores : {
		/* Contracts store declaration */
		setupContractWorkLocationList : {
			model : 'CapsPay.model.setup.ContractWorkLocation',
			autoLoad: false,
			proxy : {
				type : 'ajax',
				url : 'contractWorkLocationController/getContractWorkLocationList',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		}

	/* declaration end */
	}
});