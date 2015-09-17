/**
 * Client - Client Gross Cost Codes detail viewmodel.
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientgrosscostcodes.ClientGrossCostCodeDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientgrosscostcodedetail-viewmodel',
					requires : [ 'CapsPay.model.client.ClientGrossCostCode' ],
					stores : {
						clientGrossCostCodeMappingList : {
							model : 'CapsPay.model.client.ClientGrossCostCode',
							autoLoad : false,
							proxy : {
								type : 'ajax',
								url : 'clientGrossCostCodeController/getClientGrossCostCodeList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						},
						htgPayCodeComboList : {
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
						dayNumberComboList : {
							fields : [ 'dayNumber', 'description' ],
							data : [ {
								"dayNumber" : "5",
								"description" : "Days 1 - 5"
							}, {
								"dayNumber" : "5X",
								"description" : "Day 5"
							}, {
								"dayNumber" : "6",
								"description" : "Day 6"
							}, {
								"dayNumber" : "7",
								"description" : "Day 7"
							}
							]
						},
						dayOfWeekComboList : {
							fields : [ 'dayOfWeek', 'dayOfWeekDescription' ],
							data : [ {
								"dayOfWeek" : "6",
								"dayOfWeekDescription" : "Friday"
							}, {
								"dayOfWeek" : "7",
								"dayOfWeekDescription" : "Saturday"
							}, {
								"dayOfWeek" : "1",
								"dayOfWeekDescription" : "Sunday"
							}, {
								"dayOfWeek" : "H",
								"dayOfWeekDescription" : "Holiday"
							}
							]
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
						}
					}

				});