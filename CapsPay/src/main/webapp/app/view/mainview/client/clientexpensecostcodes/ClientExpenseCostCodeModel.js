/**
 * Client - Client Expense Cost Codes detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientexpensecostcodes.ClientExpenseCostCodeModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientexpensecostcode-viewmodel',
					requires : [ 'CapsPay.model.client.ClientExpenseCostCode' ],
					stores : {
						clientExpenseCostCodeMappingList : {
							model : 'CapsPay.model.client.ClientExpenseCostCode',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'clientExpenseCostCodeController/getClientExpenseCostCodeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						unionLocalListBasedUponContract : {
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
						scheduleListBasedUponUnion : {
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
						occCodeListBasedUponSchedule : {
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
						budgetList : {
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
						hiringLocationList : {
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
						workZoneList : {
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
						prodComboList : {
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
						expenseList : {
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
						}
					}

				});