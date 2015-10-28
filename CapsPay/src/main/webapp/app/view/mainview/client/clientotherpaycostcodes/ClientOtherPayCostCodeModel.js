/**
 * Client - Client Other Pay Cost Code detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.client.clientotherpaycostcodes.ClientOtherPayCostCodeModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.client-clientotherpaycostcode-viewmodel',
					requires : [ 'CapsPay.model.client.ClientOtherPayCostCode' ],
					stores : {
						clientOtherPayCostCodeMappingList : {
							model : 'CapsPay.model.client.ClientOtherPayCostCode',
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
						otherPayList : {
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