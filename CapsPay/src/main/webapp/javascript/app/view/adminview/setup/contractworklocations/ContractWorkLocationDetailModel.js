/**
 * This class is the view model for the set up contract work locations detail
 * view of the application.
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.adminview.setup.contractworklocations.ContractWorkLocationDetailModel',
{
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.ContractWorkLocation',
			'CapsPay.model.ComboModel' ],
	alias : 'viewmodel.setup-contractworklocationsdetail-viewmodel',
	stores : {
		/* Contracts store declaration */
		setupContractWorkLocationsList : {
			model : 'CapsPay.model.setup.ContractWorkLocation',
			// autoLoad: true,
			proxy : {
				type : 'ajax',
				url : 'contractWorkLocationController/getContractWorkLocationsList',
				reader : {
					type : 'json',
					rootProperty : 'd'
				}
			}
		}

	/* declaration end */
	}
});