/**
 * Batch - Batch Gross Cost Codes detail viewmodel.
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.batch.batchgrosscostcodes.BatchGrossCostCodeModel',
				{
					extend : 'Ext.app.ViewModel',
					alias : 'viewmodel.batch-batchgrosscostcode-viewmodel',
					requires : [ 'CapsPay.model.batch.BatchGrossCostCode' ],
					stores : {
						batchGrossCostCodeMappingList : {
							model : 'CapsPay.model.batch.BatchGrossCostCode',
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
						dayNumberComboList : {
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