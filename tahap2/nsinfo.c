// SPDX-License-Identifier: GPL-2.0
/* B3: character device /dev/nsinfo - info namespace dan cgroup suatu proses */
#include <linux/module.h>
#include <linux/miscdevice.h>
#include <linux/fs.h>
#include <linux/seq_file.h>
#include <linux/uaccess.h>
#include <linux/sched.h>
#include <linux/sched/task.h>
#include <linux/pid.h>
#include <linux/pid_namespace.h>
#include <linux/nsproxy.h>
#include <linux/utsname.h>
#include <linux/ipc_namespace.h>
#include <linux/cgroup.h>
#include <linux/cred.h>
#include <linux/user_namespace.h>
#include <linux/slab.h>
#include <net/net_namespace.h>

static int target_pid;	/* 0 = proses yang sedang membaca */

static int nsinfo_show(struct seq_file *m, void *v)
{
	int nr = READ_ONCE(target_pid);
	struct task_struct *task;
	struct pid *pid;
	struct nsproxy *ns;
	struct pid_namespace *pidns;
	char *path;

	if (nr) {
		pid = find_get_pid(nr);
		task = get_pid_task(pid, PIDTYPE_PID);
		put_pid(pid);
	} else {
		task = get_task_struct(current);
	}
	if (!task) {
		seq_printf(m, "PID %d tidak ditemukan\n", nr);
		return 0;
	}

	path = kzalloc(PATH_MAX, GFP_KERNEL);
	if (!path) {
		put_task_struct(task);
		return -ENOMEM;
	}

	seq_puts(m, "=== Kelompok 2 (SevenTree) - Host Container Mini ===\n");
	seq_printf(m, "PID      : %d\n", task_pid_vnr(task));
	seq_printf(m, "Perintah : %s\n", task->comm);

	task_lock(task);
	ns = task->nsproxy;
	if (ns) {
		/* struct mnt_namespace privat; anggota pertamanya ns_common */
		seq_printf(m, "ns mnt   : %u\n",
			   ((struct ns_common *)ns->mnt_ns)->inum);
		seq_printf(m, "ns uts   : %u\n", ns->uts_ns->ns.inum);
		seq_printf(m, "ns ipc   : %u\n", ns->ipc_ns->ns.inum);
		seq_printf(m, "ns net   : %u\n", ns->net_ns->ns.inum);
		seq_printf(m, "ns cgroup: %u\n", ns->cgroup_ns->ns.inum);
	}
	task_unlock(task);

	rcu_read_lock();
	pidns = task_active_pid_ns(task);
	if (pidns)
		seq_printf(m, "ns pid   : %u\n", pidns->ns.inum);
	seq_printf(m, "ns user  : %u\n", __task_cred(task)->user_ns->ns.inum);
	cgroup_path(task_dfl_cgroup(task), path, PATH_MAX);
	rcu_read_unlock();

	seq_printf(m, "cgroup   : %s\n", path);

	kfree(path);
	put_task_struct(task);
	return 0;
}

static int nsinfo_open(struct inode *inode, struct file *file)
{
	file->private_data = NULL;	/* diisi miscdevice, seq_file butuh NULL */
	return single_open(file, nsinfo_show, NULL);
}

static ssize_t nsinfo_write(struct file *file, const char __user *buf,
			    size_t len, loff_t *off)
{
	int nr, err;

	err = kstrtoint_from_user(buf, len, 10, &nr);
	if (err)
		return err;
	if (nr < 0)
		return -EINVAL;
	WRITE_ONCE(target_pid, nr);
	return len;
}

static const struct file_operations nsinfo_fops = {
	.owner   = THIS_MODULE,
	.open    = nsinfo_open,
	.read    = seq_read,
	.write   = nsinfo_write,
	.llseek  = seq_lseek,
	.release = single_release,
};

static struct miscdevice nsinfo_dev = {
	.minor = MISC_DYNAMIC_MINOR,
	.name  = "nsinfo",
	.fops  = &nsinfo_fops,
	.mode  = 0666,
};
module_misc_device(nsinfo_dev);

MODULE_LICENSE("GPL");
MODULE_AUTHOR("Kelompok 2 SevenTree");
MODULE_DESCRIPTION("Info namespace dan cgroup suatu proses");
