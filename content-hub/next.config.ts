import type { NextConfig } from "next";
const nextConfig:NextConfig={poweredByHeader:false,images:{remotePatterns:[{protocol:"https",hostname:"**.supabase.co"},{protocol:"https",hostname:"**.supabase.in"}],formats:["image/avif","image/webp"]}};
export default nextConfig;
