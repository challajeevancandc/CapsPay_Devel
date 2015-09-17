/**
 * Client - Client Other Pay Cost Code detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientotherpaycostcodes.ClientOtherPayCostCodeDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientotherpaycostcodedetail-viewmodel',
					requires : [ 'CapsPay.model.client.ClientOtherPayCostCode',
					             'CapsPay.model.system.OtherPayDefinition' ,
					             'CapsPay.model.setup.Union',
					             'CapsPay.model.setup.ContractUnionSchedule',
					             'CapsPay.model.setup.ContractUnionScheduleOccupation',
					             'CapsPay.model.system.HireLocation',
					             'CapsPay.model.system.WorkZone',
					             'CapsPay.model.system.OtherPayDefinition'
					             ],
					stores : {
						clientOtherPayCostCodeMappingList : {
							model : 'CapsPay.model.client.ClientOtherPayCostCode',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'clientOtherPayCostCodeController/getClientOtherPayCostCodeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						unionLocalComboListBasedUponContract : {
							model : 'CapsPay.model.setup.Union',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						scheduleComboListBasedUponUnion : {
							model : 'CapsPay.model.setup.ContractUnionSchedule',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						occupationCodeComboListBasedUponSchedule : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						budgetComboList : {
							model : 'CapsPay.model.setup.ContractUnionScheduleOccupation',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						hiringLocationComboList : {
							model : 'CapsPay.model.system.HireLocation',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						workZoneComboList : {
							model : 'CapsPay.model.system.WorkZone',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						prodComboList : {
							fields : [ 'prod', 'prodDescription' ],
							data : [ {
								"prod" : "On",
								"prodDescription" : "On Prod"
							}, {
								"prod" : "Off",
								"prodDescription" : "Off Prod"
							}
							]
						},
						otherPayComboList : {
							model : 'CapsPay.model.system.OtherPayDefinition',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : '',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					}

				});