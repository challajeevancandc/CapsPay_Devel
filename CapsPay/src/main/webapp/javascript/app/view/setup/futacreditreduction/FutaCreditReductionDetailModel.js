/**
 * Admin's setup - Futa Credit Reduction detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.futacreditreduction.FutaCreditReductionDetailModel',
				{
					extend : 'Ext.app.ViewModel',
					requires : [ 'CapsPay.model.setup.FutaCreditReduction' ],
					alias : 'viewmodel.setup-futacreditreductiondetail-viewmodel',
					stores : {
						/* Futa Credit Reduction store declaration */
						setupFutaCreditReductionList : {
							model : 'CapsPay.model.setup.FutaCreditReduction',
							autoLoad : true,
							autoDestroy : true,
							proxy : {
								type : 'ajax',
								url : 'futaCreditReductionController/getFutaCreditReductionList',
								reader : {
									type : 'json',
									rootProperty : ''
								}
							}
						}
					/* declaration end */
					}
				});