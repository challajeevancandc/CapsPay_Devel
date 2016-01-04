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
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'clientContractsController/getClientContractsList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					},
					listeners : {
						datachanged : 'onStoreDataChange'
					}
				},
				contractList : {
					model : 'CapsPay.model.setup.Contracts',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'contractController/getContractComboList',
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
				},
				clientComboList : {
					model : 'CapsPay.model.client.Clients',
					autoLoad : true,
					proxy : {
						type : 'ajax',
						url : 'clientsController/getClientItemSelectorList',
						reader : {
							type : 'json',
							rootProperty : ''
						}
					}
				}
			}

		});