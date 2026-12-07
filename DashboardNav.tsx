"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";
import {
  Users,
  Baby,
  ClipboardList,
  BarChart3,
  Settings,
  LogOut,
} from "lucide-react";

const NAV_ITEMS = [
  { href: "/dashboard/groups", label: "Бүлэг", icon: Users },
  { href: "/dashboard/children", label: "Хүүхдүүд", icon: Baby },
  { href: "/dashboard/observations", label: "Ажиглалт, тэмдэглэл", icon: ClipboardList },
  { href: "/dashboard/analytics", label: "Анализ, дүгнэлт", icon: BarChart3 },
  { href: "/dashboard/settings", label: "Тохиргоо", icon: Settings },
];

export default function DashboardNav({ teacherName }: { teacherName: string }) {
  const pathname = usePathname();
  const router = useRouter();
  const supabase = createClient();

  async function handleLogout() {
    await supabase.auth.signOut();
    router.push("/login");
    router.refresh();
  }

  return (
    <>
      {/* Desktop sidebar */}
      <aside className="hidden md:flex md:flex-col md:fixed md:inset-y-0 md:w-64 bg-white border-r border-gray-200">
        <div className="p-5 border-b border-gray-100">
          <p className="font-semibold text-[#2e5b4a] text-sm">Хүүхдийн хөгжлийн систем</p>
          <p className="text-xs text-gray-500 mt-1">{teacherName}</p>
        </div>
        <nav className="flex-1 p-3 space-y-1">
          {NAV_ITEMS.map((item) => {
            const Icon = item.icon;
            const active = pathname.startsWith(item.href);
            return (
              <Link
                key={item.href}
                href={item.href}
                className={`flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-medium transition-colors ${
                  active
                    ? "bg-[#eaf3ee] text-[#2e5b4a]"
                    : "text-gray-600 hover:bg-gray-50"
                }`}
              >
                <Icon size={18} />
                {item.label}
              </Link>
            );
          })}
        </nav>
        <div className="p-3 border-t border-gray-100">
          <button
            onClick={handleLogout}
            className="flex items-center gap-3 px-3 py-2.5 rounded-lg text-sm font-medium text-gray-600 hover:bg-gray-50 w-full"
          >
            <LogOut size={18} />
            Гарах
          </button>
        </div>
      </aside>

      {/* Mobile bottom nav */}
      <nav className="md:hidden fixed bottom-0 inset-x-0 bg-white border-t border-gray-200 flex justify-around py-2 z-10">
        {NAV_ITEMS.map((item) => {
          const Icon = item.icon;
          const active = pathname.startsWith(item.href);
          return (
            <Link
              key={item.href}
              href={item.href}
              className={`flex flex-col items-center gap-1 px-2 py-1 text-[10px] font-medium ${
                active ? "text-[#2e5b4a]" : "text-gray-400"
              }`}
            >
              <Icon size={20} />
              {item.label.split(",")[0]}
            </Link>
          );
        })}
      </nav>
    </>
  );
}
