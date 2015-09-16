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
						htgPayCodeList : {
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
						dayNumberList : {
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
						dayOfWeekList : {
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
						}
					}

				});