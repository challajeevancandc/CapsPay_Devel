/**
 * This class is the view model for the set up contract-union detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.setup.contractunions.ContractUnionModel', {
	extend : 'Ext.app.ViewModel',
	alias : 'viewmodel.setup-contractunion-viewmodel',
	requires : [ 'CapsPay.model.setup.ContractUnion'],
	stores : {
		setupContractUnionList : {
			model : 'CapsPay.model.setup.ContractUnion',
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url :'contractUnionController/getContractUnionList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		},
		unionLocalComboList : {
			model : 'CapsPay.model.setup.Union',
//			fields : [ {
//							name : 'unionId'
//						}, {
//							name : 'unionLocalId'
//						}, {
//							name : 'parentUnion'
//						}, {
//							name : 'description',
//							persist : false,
//							convert : function(value, record) {
//								var data = record.getData();
//							return data.unionId + ' -> ' + data.description;
//						}
//					} ],
			autoLoad : true,
			proxy : {
				type : 'ajax',
				url :'unionController/getUnionComboList',
				reader : {
					type : 'array',
					rootProperty : ''
				}
			}
		},
		missingContractUnionComboListByContractId : {
			fields : [ { name : 'contractUnionId' }, { name : 'unionId' }, {
							name : 'description',
							persist : false,
							convert : function(value, record) {
								var data = record.getData();
							return data.unionId + ' -> ' + data.description;
						}
					},
		 			{ name : 'unionLocalId' }],
			autoLoad : false,
			proxy : {
				type : 'ajax',
				url : 'contractUnionController/getMissingContractUnionComboListByContractId',
				extraParams : {
					contractId : ''
				},
				reader : {
					type : 'array',
					rootProperty : ''
				}
			}
		}

	}

});