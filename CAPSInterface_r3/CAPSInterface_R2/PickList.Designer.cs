namespace CAPSCSVInterface
{
    partial class PickList
    {
        /// <summary>
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Windows Form Designer generated code

        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            this.dgvPickList = new System.Windows.Forms.DataGridView();
            ((System.ComponentModel.ISupportInitialize)(this.dgvPickList)).BeginInit();
            this.SuspendLayout();
            // 
            // dgvPickList
            // 
            this.dgvPickList.ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode.AutoSize;
            this.dgvPickList.Location = new System.Drawing.Point(0, 29);
            this.dgvPickList.Name = "dgvPickList";
            this.dgvPickList.Size = new System.Drawing.Size(487, 241);
            this.dgvPickList.TabIndex = 0;
            // 
            // PickList
            // 
            this.AutoScaleDimensions = new System.Drawing.SizeF(6F, 13F);
            this.AutoScaleMode = System.Windows.Forms.AutoScaleMode.Font;
            this.ClientSize = new System.Drawing.Size(486, 273);
            this.Controls.Add(this.dgvPickList);
            this.Name = "PickList";
            this.Text = "PickList";
            this.Load += new System.EventHandler(this.PickList_Load);
            ((System.ComponentModel.ISupportInitialize)(this.dgvPickList)).EndInit();
            this.ResumeLayout(false);

        }

        #endregion

        private System.Windows.Forms.DataGridView dgvPickList;
    }
}