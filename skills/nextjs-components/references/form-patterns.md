# Form Patterns: react-hook-form + zod + shadcn/ui

## Standard Form Pattern

```typescript
"use client"

import { useForm } from "react-hook-form"
import { zodResolver } from "@hookform/resolvers/zod"
import { z } from "zod"
import { Button } from "@/components/ui/button"
import {
  Form,
  FormControl,
  FormField,
  FormItem,
  FormLabel,
  FormMessage,
} from "@/components/ui/form"
import { Input } from "@/components/ui/input"

// 1. Schema tanimla
const formSchema = z.object({
  name: z.string().min(2, "Name must be at least 2 characters"),
  email: z.string().email("Invalid email address"),
  message: z.string().min(10, "Message must be at least 10 characters"),
})

type FormValues = z.infer<typeof formSchema>

// 2. Component
export const ContactForm = () => {
  const form = useForm<FormValues>({
    resolver: zodResolver(formSchema),
    defaultValues: {
      name: "",
      email: "",
      message: "",
    },
  })

  const onSubmit = async (values: FormValues) => {
    // Server action veya API call
  }

  return (
    <Form {...form}>
      <form onSubmit={form.handleSubmit(onSubmit)} className="space-y-4">
        <FormField
          control={form.control}
          name="name"
          render={({ field }) => (
            <FormItem>
              <FormLabel>Name</FormLabel>
              <FormControl>
                <Input placeholder="John Doe" {...field} />
              </FormControl>
              <FormMessage />
            </FormItem>
          )}
        />
        {/* Diger field'lar */}
        <Button type="submit" disabled={form.formState.isSubmitting}>
          {form.formState.isSubmitting ? "Sending..." : "Send"}
        </Button>
      </form>
    </Form>
  )
}
```

## Server Action ile Form

```typescript
"use client"

import { useActionState } from "react"
import { createUser } from "@/actions/user"

export const CreateUserForm = () => {
  const [state, formAction, isPending] = useActionState(createUser, null)

  return (
    <form action={formAction} className="space-y-4">
      <input name="name" required className="..." />
      <input name="email" type="email" required className="..." />
      {state?.error && <p className="text-destructive">{state.error}</p>}
      <button type="submit" disabled={isPending}>
        {isPending ? "Creating..." : "Create User"}
      </button>
    </form>
  )
}
```

## Zod Schema Patterns

```typescript
// Reusable schemas
const emailSchema = z.string().email("Invalid email")
const passwordSchema = z.string().min(8, "Min 8 characters").regex(/[A-Z]/, "Need uppercase").regex(/[0-9]/, "Need number")

// Login
const loginSchema = z.object({
  email: emailSchema,
  password: z.string().min(1, "Required"),
})

// Register (with confirm)
const registerSchema = z.object({
  email: emailSchema,
  password: passwordSchema,
  confirmPassword: z.string(),
}).refine((data) => data.password === data.confirmPassword, {
  message: "Passwords don't match",
  path: ["confirmPassword"],
})

// Dynamic form (conditional fields)
const orderSchema = z.discriminatedUnion("type", [
  z.object({ type: z.literal("delivery"), address: z.string().min(1) }),
  z.object({ type: z.literal("pickup"), storeId: z.string().min(1) }),
])
```
