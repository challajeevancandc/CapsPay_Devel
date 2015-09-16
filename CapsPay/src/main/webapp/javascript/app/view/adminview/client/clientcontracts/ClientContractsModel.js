/**
 * Client - Client Contract detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientcontracts.ClientContractsModel',
		{
			extend : 'Ext.app.ViewModel',
			alias : 'viewmodel.client-clientcontracts-viewmodel',
			requires : [ 'CapsPay.model.client.ClientContract','CapsPay.model.setup.Contracts' ],
			stores : {
				clientContractList : {
					model : 'CapsPay.model.client.ClientContract',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'clientContractsController/getClientContractsList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				},
				contractList : {
					model : 'CapsPay.model.setup.Contracts',
					autoLoad : false,
					proxy : {
						type : 'ajax',
						url : 'commonController/getContractsList',
						extraParams : {
							filterByParam : 'deleted',
							orderByParam1 : 'contractName',
							orderByParam2 : 'contractType'

						},
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});