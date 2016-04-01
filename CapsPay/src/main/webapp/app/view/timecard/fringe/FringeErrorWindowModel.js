/**
 * Admin's setup - cost group details viewmodel
 * 
 * @author svangara
 * 
 */
Ext.define('CapsPay.view.timecard.fringe.FringeErrorWindowModel',
{
	extend : 'Ext.app.ViewModel',
	requires : ['CapsPay.model.timecard.FringeError' ],
	alias : 'viewmodel.timecard-fringe-fringeerror-viewmodel',
	stores : {
		/* agent store declaration */
		fringeErrorList : {
			model : 'CapsPay.model.timecard.FringeError',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'hourTimecardController/getFringeErrorsList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});