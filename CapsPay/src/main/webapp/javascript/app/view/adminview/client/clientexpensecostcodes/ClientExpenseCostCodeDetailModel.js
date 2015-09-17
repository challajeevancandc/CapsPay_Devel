/**
 * Client - Client Expense Cost Codes detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientexpensecostcodes.ClientExpenseCostCodeDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientexpensecostcodedetail-viewmodel',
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
							//model : 'CapsPay.model.system.HireLocation',
							fields:[{name : 'prod'}],
							autoLoad : false,
							data : [
							        {prod : 'On'},
							        {prod : 'Off'}
							        ]
							
						},
						expenseComboList : {
							model : 'CapsPay.model.system.ExpenseDefinition',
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