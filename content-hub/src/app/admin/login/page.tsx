import type {Metadata} from "next";
import LoginForm from "@/components/login-form";
export const metadata:Metadata={title:"Admin sign in",robots:{index:false,follow:false}};
export default function LoginPage(){return <LoginForm/>}
