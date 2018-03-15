using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Text;
using System.Windows.Forms;
using System.Configuration;
using System.Data.SqlClient;
using System.Collections;
using System.Globalization;
using System.Threading;

namespace CAPSCSVInterface
{
    public partial class BarryPerftype : Form
    {
        frmManualInterface form = new frmManualInterface();
        public SqlConnection sqlConn1;
        //DataTable dt;
        DataSet ds = new DataSet();
        SqlConnection cs;
        SqlDataAdapter da = new SqlDataAdapter();
        BindingSource tablenameBS = new BindingSource();

        public int x;


        CAPSCSVInterface.frmManualInterface m_TheParentForm;
        DataTable m_dtOccCodeInput;


        public CAPSCSVInterface.frmManualInterface TheParentForm
        {
            set
            {
                m_TheParentForm = value;
            }
        }



        public DataTable OccCodeInputTable
        {
            get
            {
                return m_dtOccCodeInput;
            }
            set
            {
                m_dtOccCodeInput = value;
                dgvIncomingOccCodes.DataSource = m_dtOccCodeInput;
            }
        }



        public BarryPerftype()
        {
            InitializeComponent();
        }
        public BarryPerftype(String argCon)
        {
            cs = new SqlConnection(argCon);
            InitializeComponent();
        }
        private void BarryPerftype_Load(object sender, EventArgs e)
        {
            //SqlConnection cs = new SqlConnection("Data Source=colodb; Initial Catalog = capsuniv; User Id=amlogin; Password=AM_sq1");
            /*
            da.SelectCommand = new SqlCommand("select id,[Position],cperftype from int_barry_perftype where userid = @suserid", cs);
            da.SelectCommand.Parameters.Add("@suserid", SqlDbType.Char).Value = form.username;
            cs.Open();
            da.Fill(ds);
            dgvIncomingOccCodes.DataSource = ds.Tables[0];

            da.SelectCommand.ExecuteNonQuery();
            tablenameBS.DataSource = ds.Tables[0];
            
            textBox1.DataBindings.Add(new Binding("Text", tablenameBS, "position"));
            textBox2.DataBindings.Add(new Binding("Text", tablenameBS, "cperftype"));

            dgUpdate();
            cs.Close();
             */
            dgvIncomingOccCodes.DataSource = this.m_dtOccCodeInput;

            txtCapsPayOccCode.Focus();
        }

        private void FIRST_Click(object sender, EventArgs e)
        {
            dgUpdate();
            records();
            tablenameBS.MoveFirst();
        }

        private void UP_Click(object sender, EventArgs e)
        {
            dgUpdate();
            records();
            tablenameBS.MovePrevious();
        }

        private void DOWN_Click(object sender, EventArgs e)
        {
            dgUpdate();
            records();
            tablenameBS.MoveNext();  
        }

        private void LAST_Click(object sender, EventArgs e)
        {
            dgUpdate();
            records();
            tablenameBS.MoveLast();
        }

        private void dgUpdate()
        {
            dgvIncomingOccCodes.ClearSelection();
            dgvIncomingOccCodes.Rows[tablenameBS.Position].Selected = true;
        }

        private void UPDATE_Click(object sender, EventArgs e)
        {
            da.UpdateCommand = new SqlCommand("Update int_barry_perftype set cperftype = @b where id = @id and userid  = @suserid ", cs);
            da.UpdateCommand.Parameters.Add("@b", SqlDbType.Char).Value = txtCapsPayOccCode.Text;
            da.UpdateCommand.Parameters.Add("@id", SqlDbType.Int).Value = ds.Tables[0].Rows[tablenameBS.Position][0];
            da.UpdateCommand.Parameters.Add("@suserid", SqlDbType.Char).Value = form.username;
            cs.Open();
            da.UpdateCommand.ExecuteNonQuery();
            cs.Close();
            dgUpdate();
            records();
            tablenameBS.MoveNext();
            txtCapsPayOccCode.Focus();
        }

        private void REFRESH_Click(object sender, EventArgs e)
        {
            //SqlConnection cs = new SqlConnection("Data Source=colodb; Initial Catalog = capsuniv; User Id=amlogin; Password=AM_sq1");
            da.SelectCommand = new SqlCommand("select id,[Position],cperftype from int_barry_perftype where userid = @suserid", cs);
            da.SelectCommand.Parameters.Add("@suserid", SqlDbType.Char).Value = form.username;
            cs.Open();
            ds.Clear();
            da.Fill(ds);

            dgvIncomingOccCodes.DataSource = ds.Tables[0];

            da.SelectCommand.ExecuteNonQuery();
            //tablenameBS.DataSource = ds.Tables[0];


            // textBox1.DataBindings.Add(new Binding("Text", tablenameBS, "a"));
            // textBox2.DataBindings.Add(new Binding("Text", tablenameBS, "b"));

            cs.Close();
        }
        private void records()
        {
            Rowno.Text = "Record " + (tablenameBS.Position + 1) + " of " + (tablenameBS.Count);

        }

        private void Rowno_Click(object sender, EventArgs e)
        {
            Rowno.Text = "Row " + (tablenameBS.Position + 1) + " of " + (tablenameBS.Count);
        }

        private void DONE_Click(object sender, EventArgs e)
        {
            form.a = 1;
            x = 1;
        }

        private void DONE_MouseClick(object sender, MouseEventArgs e)
        {
            x = 1;
            form.a = 1;

            Close();
            form.a = 1;
        }

        private void dgvIncomingOccCodes_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            System.Console.WriteLine("dgvIncomingOccCodes_CellClick::Row index={0}", e.RowIndex);
            txtContractId.Text = dgvIncomingOccCodes["idContract", e.RowIndex].Value.ToString();
            txtExcelOccCode.Text = dgvIncomingOccCodes["Excel Occ Code", e.RowIndex].Value.ToString();
            txtCapsPayOccCode.Text = dgvIncomingOccCodes["CapsPay_Occ_Code", e.RowIndex].Value.ToString();
        }







    }
}
