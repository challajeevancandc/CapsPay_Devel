/**
 * Admin's setup - disk format detail viewmodel
 * 
 * @author kshahu
 * 
 */
Ext.define('CapsPay.view.setup.diskformat.DiskFormatDetailModel', {
	extend : 'Ext.app.ViewModel',
	requires : [ 'CapsPay.model.setup.DiskFormat' ],
	alias : 'viewmodel.setupdiskformatdetailviewmodel',
	stores : {
		/* DiskFormat store declaration */
		setupDiskFormatList : {
			model : 'CapsPay.model.setup.DiskFormat',
			autoLoad : false,
			autoDestroy : true,
			proxy : {
				type : 'ajax',
				url : 'diskFormatController/getDiskFormatList',
				reader : {
					type : 'json',
					rootProperty : ''
				}
			}
		}
	/* declaration end */
	}
});